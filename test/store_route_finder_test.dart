import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/store_layout.dart';
import 'package:smart_shopping_cart/services/store_route_finder.dart';

void main() {
  test('every catalog product has a distinct, shelf-adjacent location', () {
    final productIds = demoProducts.map((product) => product.id).toSet();
    expect(StoreLayout.productLocations.keys.toSet(), productIds);
    expect(
      StoreLayout.productLocations.values
          .map((location) => location.position)
          .toSet(),
      hasLength(demoProducts.length),
    );
    expect(
      StoreLayout.productLocations.values
          .map((location) => location.aisle)
          .toSet(),
      containsAll([2, 3, 4]),
    );
    for (final entry in StoreLayout.productLocations.entries) {
      final location = entry.value;
      expect(location.department, isNotEmpty);
      expect(location.shelf, greaterThan(0));
      expect(
        StoreLayout.nodes[location.approachNodeId],
        location.position,
        reason: entry.key,
      );
    }
  });

  test('routes reach each accessible point without crossing a shelf', () {
    for (final entry in StoreLayout.productLocations.entries) {
      final route = routeToProduct(entry.key);
      expect(route, isNotNull, reason: entry.key);
      expect(route!.nodeIds.first, StoreLayout.entranceNodeId);
      expect(route.nodeIds.last, entry.value.approachNodeId);
      expect(route.points.last, entry.value.position);
      for (var index = 1; index < route.points.length; index++) {
        expect(
          StoreLayout.isWalkableSegment(
            route.points[index - 1],
            route.points[index],
          ),
          isTrue,
          reason:
              '${entry.key}: ${route.nodeIds[index - 1]} -> '
              '${route.nodeIds[index]}',
        );
      }
    }
  });

  test(
    'rejects a graph edge through a shelf and reports unreachable targets',
    () {
      const nodes = {'start': Offset(250, 300), 'goal': Offset(400, 300)};
      const connections = {
        'start': ['goal'],
        'goal': ['start'],
      };
      expect(
        const StoreRouteFinder().findRoute(
          startNodeId: 'start',
          destinationNodeId: 'goal',
          nodes: nodes,
          connections: connections,
        ),
        isNull,
      );
      expect(
        const StoreRouteFinder().findRoute(
          startNodeId: 'start',
          destinationNodeId: 'missing',
          nodes: nodes,
          connections: connections,
        ),
        isNull,
      );
      expect(routeToProduct('P999'), isNull);
    },
  );

  test('directions reflect route turns and the selected shelf', () {
    final location = StoreLayout.productLocations['P001']!;
    final route = routeToProduct('P001')!;
    final instructions = directionsFor(route, location);
    expect(instructions.first, 'Start at the store entrance');
    expect(instructions, contains('Continue into aisle 2'));
    expect(instructions.last, 'Your item is at shelf 1');
    expect(instructions.any((step) => step.startsWith('Turn ')), isTrue);
  });
}
