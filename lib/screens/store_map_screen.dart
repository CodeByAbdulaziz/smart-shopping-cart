import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/store_layout.dart';
import '../l10n/app_strings.dart';
import '../models/product.dart';
import '../services/store_route_finder.dart';
import '../widgets/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_art.dart';

class StoreMapScreen extends StatefulWidget {
  const StoreMapScreen({
    super.key,
    required this.products,
    this.initialProductId,
    this.startingPointId = StoreLayout.entranceNodeId,
  });

  final List<Product> products;
  final String? initialProductId;
  final String startingPointId;

  @override
  State<StoreMapScreen> createState() => _StoreMapScreenState();
}

class _StoreMapScreenState extends State<StoreMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _routeAnimation;
  late final TransformationController _mapTransform;
  String? _selectedProductId;
  Size? _viewportSize;
  double _minimumScale = 0.25;
  bool _isPlaying = false;
  bool? _reducedMotion;

  Product? get _selectedProduct {
    for (final product in widget.products) {
      if (product.id == _selectedProductId) return product;
    }
    return null;
  }

  StoreFloorPlan get _layout =>
      StoreLayout.forStore(widget.products.first.storeId);

  StoreLocation? get _location => _layout.productLocations[_selectedProductId];

  StoreRoute? get _route {
    final id = _selectedProductId;
    if (id == null || _location == null) return null;
    return const StoreRouteFinder().findRoute(
      startNodeId: widget.startingPointId,
      destinationNodeId: _location!.approachNodeId,
      nodes: _layout.nodes,
      connections: _layout.connections,
      isWalkable: _layout.isWalkableSegment,
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedProductId =
        widget.products.any((p) => p.id == widget.initialProductId)
        ? widget.initialProductId
        : null;
    _routeAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6500),
    )..addStatusListener(_onAnimationStatus);
    _mapTransform = TransformationController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion == reduced) return;
    _reducedMotion = reduced;
    if (reduced) {
      _routeAnimation.stop();
      _isPlaying = false;
      _routeAnimation.value = 1;
    } else if (_route != null) {
      _isPlaying = true;
      _routeAnimation.forward();
    }
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (!mounted) return;
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  void dispose() {
    _routeAnimation
      ..removeStatusListener(_onAnimationStatus)
      ..dispose();
    _mapTransform.dispose();
    super.dispose();
  }

  void _selectProduct(String? id) {
    setState(() {
      _selectedProductId = id;
      _isPlaying = false;
    });
    _routeAnimation.stop();
    if (id == null || _location == null || _route == null) {
      _routeAnimation.value = 0;
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _routeAnimation.value = 1;
    } else {
      _routeAnimation
        ..value = 0
        ..forward();
      setState(() => _isPlaying = true);
    }
  }

  void _play() {
    if (_route == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _routeAnimation.value = 1;
      return;
    }
    setState(() => _isPlaying = true);
    _routeAnimation.forward();
  }

  void _pause() {
    _routeAnimation.stop();
    setState(() => _isPlaying = false);
  }

  void _replay() {
    if (_route == null) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _routeAnimation.value = 1;
      return;
    }
    _routeAnimation.value = 0;
    setState(() => _isPlaying = true);
    _routeAnimation.forward();
  }

  void _fitMap() {
    final viewport = _viewportSize;
    if (viewport == null || viewport.isEmpty) return;
    final scale = math.min(
      viewport.width / StoreLayout.mapSize.width,
      viewport.height / StoreLayout.mapSize.height,
    );
    final minimumScale = scale * 0.96;
    if (_minimumScale != minimumScale) {
      setState(() => _minimumScale = minimumScale);
    }
    _mapTransform.value = Matrix4.identity()
      ..translateByDouble(
        (viewport.width - StoreLayout.mapSize.width * minimumScale) / 2,
        (viewport.height - StoreLayout.mapSize.height * minimumScale) / 2,
        0,
        1,
      )
      ..scaleByDouble(minimumScale, minimumScale, 1, 1);
  }

  void _zoom(double factor) {
    final viewport = _viewportSize;
    if (viewport == null) return;
    final currentScale = _mapTransform.value.storage[0].abs();
    final nextScale = (currentScale * factor)
        .clamp(_minimumScale, 3.2)
        .toDouble();
    final ratio = nextScale / currentScale;
    _mapTransform.value = Matrix4.identity()
      ..translateByDouble(viewport.width / 2, viewport.height / 2, 0, 1)
      ..scaleByDouble(ratio, ratio, 1, 1)
      ..translateByDouble(-viewport.width / 2, -viewport.height / 2, 0, 1)
      ..multiply(_mapTransform.value);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedProduct;
    final location = _location;
    final route = _route;
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: const LText('Store map')),
      body: SafeArea(
        child: PageBody(
          maxWidth: 1160,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeading(
                eyebrow: 'In-store navigation',
                title: 'Demo store layout',
                subtitle:
                    'Explore the aisles and preview a route to any product.',
              ),
              DropdownButtonFormField<String>(
                key: const Key('map-product-picker'),
                initialValue: _selectedProductId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: context.tr('Find a product'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
                hint: const LText('Choose a product to preview its location'),
                items: widget.products
                    .map(
                      (product) => DropdownMenuItem(
                        value: product.id,
                        child: Text(
                          context.tr(product.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _selectProduct,
              ),
              if (selected != null && location != null) ...[
                const SizedBox(height: 14),
                _DestinationCard(product: selected, location: location),
              ] else if (selected != null) ...[
                const SizedBox(height: 14),
                const InfoNote(
                  'Product location is not available in this demo layout.',
                  icon: Icons.location_off_outlined,
                ),
              ],
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEE8),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: border),
                  boxShadow: [
                    BoxShadow(
                      color: ink.withValues(alpha: 0.06),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).width < 600 ? 310 : 480,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      if (_viewportSize != size) {
                        _viewportSize = size;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && _viewportSize == size) _fitMap();
                        });
                      }
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          InteractiveViewer(
                            key: const Key('store-map-view'),
                            transformationController: _mapTransform,
                            constrained: false,
                            alignment: Alignment.topLeft,
                            minScale: _minimumScale,
                            maxScale: 3.2,
                            boundaryMargin: const EdgeInsets.all(240),
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: StoreLayout.mapSize.width,
                              height: StoreLayout.mapSize.height,
                              child: AnimatedBuilder(
                                animation: _routeAnimation,
                                builder: (context, _) => CustomPaint(
                                  key: const Key('store-map-canvas'),
                                  painter: _StoreMapPainter(
                                    language: strings.language,
                                    layout: _layout,
                                    product: selected,
                                    location: location,
                                    route: route,
                                    routeProgress: _routeAnimation.value,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: _MapControls(
                              onZoomIn: () => _zoom(1.3),
                              onZoomOut: () => _zoom(1 / 1.3),
                              onReset: _fitMap,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  const _PreviewBadge(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton.filledTonal(
                        key: const Key('route-play-pause'),
                        tooltip: context.tr(_isPlaying ? 'Pause' : 'Play'),
                        onPressed: route == null
                            ? null
                            : _isPlaying
                            ? _pause
                            : _play,
                        icon: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        key: const Key('route-replay'),
                        onPressed: route == null ? null : _replay,
                        icon: const Icon(Icons.replay_rounded),
                        label: const LText('Replay'),
                      ),
                    ],
                  ),
                ],
              ),
              if (route != null && location != null) ...[
                const SizedBox(height: 10),
                _DirectionsCard(instructions: directionsFor(route, location)),
              ] else if (selected == null) ...[
                const SizedBox(height: 4),
                const InfoNote(
                  'Choose a product to show its location and an accessible route from the entrance.',
                ),
              ] else ...[
                const SizedBox(height: 4),
                const InfoNote(
                  'No walkable route is available for this product.',
                  icon: Icons.route_outlined,
                ),
              ],
              const SizedBox(height: 12),
              const InfoNote(
                'This is a demo store layout. Routes are previews only—not live tracking or physical robot navigation.',
                icon: Icons.info_outline_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.product, required this.location});

  final Product product;
  final StoreLocation location;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        if (product.hasDisplayPhoto) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: ColoredBox(
              color: Color(product.backgroundColor),
              child: SizedBox(
                width: 82,
                child: ProductArt(product: product, height: 82),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Your destination'),
              const SizedBox(height: 4),
              LText(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 7,
                runSpacing: 3,
                children: [
                  LText(
                    location.department,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                  LText(
                    'Aisle ${location.aisle}',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                  LText(
                    'Shelf ${location.shelf}',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.location_on_rounded, color: forest),
      ],
    ),
  );
}

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF1E1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.route_rounded, size: 16, color: forest),
        const SizedBox(width: 6),
        const Flexible(
          child: LText(
            'Route preview · not live tracking',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: forest,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MapControls extends StatelessWidget {
  const _MapControls({
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 3,
    borderRadius: BorderRadius.circular(14),
    child: Row(
      children: [
        IconButton(
          tooltip: context.tr('Zoom in'),
          onPressed: onZoomIn,
          icon: const Icon(Icons.add_rounded),
          constraints: const BoxConstraints.tightFor(width: 44, height: 48),
        ),
        IconButton(
          tooltip: context.tr('Zoom out'),
          onPressed: onZoomOut,
          icon: const Icon(Icons.remove_rounded),
          constraints: const BoxConstraints.tightFor(width: 44, height: 48),
        ),
        IconButton(
          tooltip: context.tr('Reset view'),
          onPressed: onReset,
          icon: const Icon(Icons.center_focus_strong_rounded),
          constraints: const BoxConstraints.tightFor(width: 44, height: 48),
        ),
      ],
    ),
  );
}

class _DirectionsCard extends StatelessWidget {
  const _DirectionsCard({required this.instructions});

  final List<String> instructions;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.directions_walk_rounded, color: forest),
            const SizedBox(width: 8),
            LText('Directions', style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        const SizedBox(height: 10),
        for (var index = 0; index < instructions.length; index++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 23,
                  height: 23,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF1E1),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: forest,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(child: LText(instructions[index])),
              ],
            ),
          ),
      ],
    ),
  );
}

class _StoreMapPainter extends CustomPainter {
  const _StoreMapPainter({
    required this.language,
    required this.layout,
    required this.product,
    required this.location,
    required this.route,
    required this.routeProgress,
  });

  final String language;
  final StoreFloorPlan layout;
  final Product? product;
  final StoreLocation? location;
  final StoreRoute? route;
  final double routeProgress;

  bool get _arabic => language == 'ar';
  Color get accent =>
      layout.storeId == StoreId.equipment ? const Color(0xFF244C72) : forest;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(
      layout.storeId == StoreId.equipment
          ? const Color(0xFFE5EAF2)
          : const Color(0xFFE9EEE8),
      BlendMode.src,
    );
    final floor = RRect.fromRectAndRadius(
      StoreLayout.floorBounds,
      const Radius.circular(22),
    );
    canvas.drawShadow(
      Path()..addRRect(floor),
      const Color(0xFF243E30).withValues(alpha: 0.16),
      18,
      true,
    );
    canvas.drawRRect(floor, Paint()..color = const Color(0xFFFCFBF7));
    canvas.drawRRect(
      floor,
      Paint()
        ..color = const Color(0xFFD8E1D6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawAisles(canvas);
    _drawCheckout(canvas);
    _drawShelves(canvas);
    _drawEntrance(canvas);
    _drawRoute(canvas);
    _drawStartMarker(canvas);
    _drawDestination(canvas);
  }

  void _drawAisles(Canvas canvas) {
    final aislePaint = Paint()
      ..color = const Color(0xFFEAF1E8)
      ..strokeWidth = 25
      ..strokeCap = StrokeCap.round;
    final edgePaint = Paint()
      ..color = const Color(0xFFDCE7D9)
      ..strokeWidth = 29
      ..strokeCap = StrokeCap.round;
    for (final entry in layout.connections.entries) {
      final start = layout.nodes[entry.key]!;
      for (final next in entry.value) {
        final end = layout.nodes[next]!;
        if (!layout.isWalkableSegment(start, end)) continue;
        canvas.drawLine(start, end, edgePaint);
        canvas.drawLine(start, end, aislePaint);
      }
    }
    final seen = <int>{};
    for (final location in layout.productLocations.values) {
      if (!seen.add(location.aisle)) continue;
      final point = layout.nodes[location.aisleNodeId]!;
      _label(
        canvas,
        point + const Offset(0, 24),
        'Aisle ${location.aisle}',
        13,
        const Color(0xFF52646E),
        bold: true,
      );
    }
  }

  void _drawCheckout(Canvas canvas) {
    final rect = RRect.fromRectAndRadius(
      layout.checkout,
      const Radius.circular(13),
    );
    canvas.drawRRect(
      rect.shift(const Offset(0, 5)),
      Paint()..color = const Color(0xFFB5C9B0).withValues(alpha: 0.4),
    );
    canvas.drawRRect(rect, Paint()..color = const Color(0xFFE2ECDE));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFCEDBC9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (var index = 0; index < 3; index++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            layout.checkout.left + 17 + index * 51,
            layout.checkout.top + 17,
            39,
            20,
          ),
          const Radius.circular(5),
        ),
        Paint()..color = Colors.white,
      );
    }
    _label(
      canvas,
      layout.checkout.bottomCenter - const Offset(0, 14),
      'Checkout area',
      13,
      accent,
      bold: true,
    );
  }

  void _drawShelves(Canvas canvas) {
    for (final shelf in layout.shelves) {
      final bounds = shelf.bounds;
      final side = Path()
        ..moveTo(bounds.right - 1, bounds.top + 6)
        ..lineTo(bounds.right + 8, bounds.top)
        ..lineTo(bounds.right + 8, bounds.bottom - 8)
        ..lineTo(bounds.right - 1, bounds.bottom);
      canvas.drawShadow(side, const Color(0xFF243E30), 8, true);
      canvas.drawPath(side, Paint()..color = const Color(0xFFC9D2C6));
      final front = RRect.fromRectAndRadius(bounds, const Radius.circular(10));
      canvas.drawShadow(
        Path()..addRRect(front),
        const Color(0xFF243E30).withValues(alpha: 0.17),
        9,
        true,
      );
      canvas.drawRRect(front, Paint()..color = Colors.white);
      canvas.drawRRect(
        front,
        Paint()
          ..color = const Color(0xFFD9E2D6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      for (var y = bounds.top + 35; y < bounds.bottom - 10; y += 52) {
        canvas.drawLine(
          Offset(bounds.left + 8, y),
          Offset(bounds.right - 8, y),
          Paint()
            ..color = const Color(0xFFE8ECE5)
            ..strokeWidth = 2,
        );
        canvas.drawCircle(
          Offset(bounds.left + 18, y + 15),
          4,
          Paint()..color = const Color(0xFFA8C1A3),
        );
        canvas.drawCircle(
          Offset(bounds.center.dx, y + 15),
          4,
          Paint()..color = const Color(0xFFE5C484),
        );
        canvas.drawCircle(
          Offset(bounds.right - 18, y + 15),
          4,
          Paint()..color = const Color(0xFFB9C9D8),
        );
      }
      _label(
        canvas,
        shelf.labelPoint,
        shelf.department,
        14,
        const Color(0xFF40594A),
        bold: true,
      );
    }
  }

  void _drawEntrance(Canvas canvas) {
    final entrance = layout.nodes[StoreLayout.entranceNodeId]!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: entrance, width: 88, height: 20),
        const Radius.circular(9),
      ),
      Paint()..color = const Color(0xFFDAEBDD),
    );
    canvas.drawLine(
      entrance + const Offset(-27, -8),
      entrance + const Offset(-27, 8),
      Paint()
        ..color = accent
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      entrance + const Offset(27, -8),
      entrance + const Offset(27, 8),
      Paint()
        ..color = accent
        ..strokeWidth = 2,
    );
    _label(
      canvas,
      entrance + const Offset(0, 25),
      'Store entrance',
      13,
      accent,
      bold: true,
    );
  }

  void _drawStartMarker(Canvas canvas) {
    final entrance = layout.nodes[StoreLayout.entranceNodeId]!;
    canvas.drawCircle(entrance, 12, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawCircle(entrance, 8, Paint()..color = accent);
    canvas.drawCircle(entrance, 3, Paint()..color = Colors.white);
  }

  void _drawDestination(Canvas canvas) {
    final destination = location?.position;
    if (destination == null) return;
    final color = const Color(0xFFCE6046);
    canvas.drawCircle(
      destination,
      23,
      Paint()..color = color.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      destination,
      14,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(destination, 10, Paint()..color = color);
    canvas.drawCircle(destination, 3, Paint()..color = Colors.white);
    final label = RRect.fromRectAndRadius(
      Rect.fromLTWH(destination.dx - 48, destination.dy - 39, 96, 22),
      const Radius.circular(8),
    );
    canvas.drawRRect(label, Paint()..color = const Color(0xFF193B2B));
    _label(
      canvas,
      Offset(destination.dx, destination.dy - 28),
      product == null ? 'Destination' : AppStrings(language).t(product!.name),
      10,
      Colors.white,
      bold: true,
      maxWidth: 90,
    );
  }

  void _drawRoute(Canvas canvas) {
    final points = route?.points;
    if (points == null || points.length < 2) return;
    final fullPath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      fullPath.lineTo(point.dx, point.dy);
    }
    final metrics = fullPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final totalLength = metrics.fold<double>(
      0,
      (sum, metric) => sum + metric.length,
    );
    var remaining = totalLength * routeProgress;
    final visiblePath = Path();
    for (final metric in metrics) {
      if (remaining <= 0) break;
      final length = math.min(remaining, metric.length);
      visiblePath.addPath(metric.extractPath(0, length), Offset.zero);
      remaining -= length;
    }
    canvas.drawPath(
      visiblePath,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      visiblePath,
      Paint()
        ..color = accent
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    final travelled = totalLength * routeProgress;
    var distance = travelled;
    ui.Tangent? tangent;
    for (final metric in metrics) {
      if (distance <= metric.length) {
        tangent = metric.getTangentForOffset(distance);
        break;
      }
      distance -= metric.length;
    }
    tangent ??= metrics.last.getTangentForOffset(metrics.last.length);
    if (tangent == null) return;
    final point = tangent.position;
    canvas.drawCircle(point, 13, Paint()..color = Colors.white);
    canvas.drawCircle(point, 10, Paint()..color = const Color(0xFFE09B45));
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.rotate(tangent.angle);
    canvas.drawPath(
      Path()
        ..moveTo(6, 0)
        ..lineTo(-4, -4.5)
        ..lineTo(-2, 0)
        ..lineTo(-4, 4.5)
        ..close(),
      Paint()..color = Colors.white,
    );
    canvas.restore();
    if (routeProgress >= 1) {
      canvas.drawCircle(
        location!.position,
        30,
        Paint()
          ..color = const Color(0xFFCE6046).withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
  }

  void _label(
    Canvas canvas,
    Offset center,
    String value,
    double fontSize,
    Color color, {
    bool bold = false,
    double? maxWidth,
  }) {
    final text = AppStrings(language).t(value);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          fontFamily: _arabic ? 'NotoSansArabic' : 'Roboto',
        ),
      ),
      textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? 150);
    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _StoreMapPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.language != language ||
      oldDelegate.product != product ||
      oldDelegate.location != location ||
      oldDelegate.route != route ||
      oldDelegate.routeProgress != routeProgress;
}
