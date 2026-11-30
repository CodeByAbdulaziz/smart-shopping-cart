import 'data/retired_products.dart';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/demo_products.dart';
import 'data/equipment_products.dart';
import 'l10n/app_strings.dart';
import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/home_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/product_details_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/products_screen.dart';
import 'screens/scanner_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/store_map_screen.dart';
import 'services/app_session.dart';
import 'services/auth_service.dart';
import 'services/cart_controller.dart';
import 'services/local_store.dart';
import 'services/product_catalog.dart';
import 'services/product_links.dart';
import 'services/qr_scan_service.dart';
import 'widgets/app_theme.dart';
import 'widgets/common.dart';

class SmartShoppingApp extends StatefulWidget {
  const SmartShoppingApp({
    super.key,
    this.controller,
    this.session,
    this.initialRoute,
  });
  final CartController? controller;
  final AppSession? session;
  final String? initialRoute;
  @override
  State<SmartShoppingApp> createState() => _SmartShoppingAppState();
}

class _SmartShoppingAppState extends State<SmartShoppingApp> {
  late final CartController cart, equipmentCart;
  late final AppSession session;
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final navigatorKey = GlobalKey<NavigatorState>();
  final Map<StoreId, ScanFeedback?> _lastFeedback = {};
  final Map<StoreId, AllergyAlert?> _lastAllergyAlert = {};
  StoreId _legacyStore = StoreId.supermarket;

  @override
  void initState() {
    super.initState();
    session =
        widget.session ??
        AppSession(store: MemoryStore(), auth: GuestAuthService());
    cart =
        widget.controller ??
        CartController(
          catalog: ProductCatalog(demoProducts),
          scanner: LocalQrScanService(),
          store: session.store,
        );
    equipmentCart = CartController(
      catalog: ProductCatalog(equipmentProducts),
      scanner: LocalQrScanService(),
      store: session.store,
    );
    for (final controller in [cart, equipmentCart]) {
      controller.onCheckout = session.rememberOrder;
      controller.allergyCheck = session.allergensIn;
      controller.addListener(_showScanFeedback);
      controller.addListener(_showAllergyAlert);
    }
  }

  void _showAllergyAlert() {
    for (final controller in [cart, equipmentCart]) {
      final alert = controller.allergyAlert;
      if (identical(alert, _lastAllergyAlert[controller.storeId])) continue;
      _lastAllergyAlert[controller.storeId] = alert;
      final context = navigatorKey.currentContext;
      if (alert == null || context == null) continue;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const Key('allergy-dialog'),
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFAA3737),
            size: 40,
          ),
          title: const LText('Allergy warning'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LText(
                alert.product.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(allergyMessage(dialogContext, alert.allergens)),
            ],
          ),
          actions: [
            TextButton(
              key: const Key('allergy-remove'),
              onPressed: () {
                controller.decrease(alert.product);
                Navigator.of(dialogContext).pop();
              },
              child: const LText('Remove from cart'),
            ),
            FilledButton(
              key: const Key('allergy-keep'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const LText('Keep it'),
            ),
          ],
        ),
      );
    }
  }

  void _showScanFeedback() {
    for (final controller in [cart, equipmentCart]) {
      final feedback = controller.scanFeedback;
      if (identical(feedback, _lastFeedback[controller.storeId])) continue;
      _lastFeedback[controller.storeId] = feedback;
      if (feedback == null) continue;
      messenger.currentState?.hideCurrentSnackBar();
      messenger.currentState?.showSnackBar(
        SnackBar(
          content: LText(feedback.message),
          backgroundColor: feedback.success ? forest : const Color(0xFFAA3737),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final controller in [cart, equipmentCart]) {
      controller.removeListener(_showScanFeedback);
      controller.removeListener(_showAllergyAlert);
      controller.onCheckout = null;
    }
    if (widget.controller == null) cart.dispose();
    equipmentCart.dispose();
    if (widget.session == null) session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) => SessionScope(
      session: session,
      child: MaterialApp(
        title: 'SmartCart Marketplace',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(
          arabic: session.locale.languageCode == 'ar',
          storeId: null,
        ),
        locale: session.locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        scaffoldMessengerKey: messenger,
        navigatorKey: navigatorKey,
        initialRoute: widget.initialRoute,
        onGenerateRoute: _route,
        onGenerateInitialRoutes: (path) => [
          _route(const RouteSettings(name: '/')),
          if (path != '/') _route(RouteSettings(name: path)),
        ],
      ),
    ),
  );

  Route<void> _route(RouteSettings settings) {
    final path = settings.name ?? '/';
    final id = ProductLinks.idFromPath(path);
    final product = id == null
        ? null
        : cart.catalog.findById(id) ?? equipmentCart.catalog.findById(id);
    final explicitStore = path.startsWith('/equipment')
        ? StoreId.equipment
        : path.startsWith('/supermarket')
        ? StoreId.supermarket
        : null;
    final retired = retiredEquipment[id];
    final store =
        product?.storeId ??
        explicitStore ??
        (retired == null ? _legacyStore : StoreId.equipment);
    final controller = store == StoreId.supermarket ? cart : equipmentCart;
    if (product != null || explicitStore != null) _legacyStore = store;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) {
        Widget screen;
        if (path == '/') {
          screen = const _EntryGate();
        } else if (path == '/profile') {
          screen = const ProfileScreen();
        } else if (path == '/supermarket/choose') {
          screen = const SupermarketPickerScreen();
        } else if (product != null) {
          screen = ProductDetailsScreen(product: product, cart: controller);
        } else if (path == '/cart' || path == '/${store.name}/cart') {
          screen = Scaffold(
            appBar: AppBar(
              title: LText(
                store == StoreId.supermarket
                    ? 'Supermarket cart'
                    : 'Equipment cart',
              ),
              actions: [_marketplaceButton(context)],
            ),
            body: CartScreen(
              cart: controller,
              onBrowse: () =>
                  Navigator.of(context).pushNamed('/${store.name}/products'),
              onNewTrip: () => Navigator.of(context).pushNamedAndRemoveUntil(
                '/${store.name}',
                (route) => route.isFirst,
              ),
            ),
          );
        } else if (path == '/store-map' || path == '/${store.name}/map') {
          screen = StoreMapScreen(
            products: controller.catalog.products,
            initialProductId: settings.arguments is String
                ? settings.arguments as String
                : null,
          );
        } else if (path == '/${store.name}' ||
            path == '/${store.name}/products' ||
            path == '/${store.name}/saved') {
          screen = ShoppingShell(
            cart: controller,
            initialPage: path.endsWith('/products')
                ? 0
                : path.endsWith('/saved')
                ? 3
                : -1,
            initialCategory: settings.arguments is String
                ? settings.arguments as String
                : null,
          );
        } else {
          screen = Scaffold(
            appBar: AppBar(title: const LText('Product not found')),
            body: PageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (retired != null) ...[
                    LText(
                      retired,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(id!, textDirection: TextDirection.ltr),
                    const InfoNote(
                      'This item has been removed from Equipment & Electronics.',
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context)
                              .pushReplacementNamed('/equipment/products'),
                      child: const LText('Browse equipment'),
                    ),
                  ] else
                    const InfoNote(
                      'This product link is invalid or no longer available.',
                    ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil('/', (_) => false),
                    child: const LText('Choose a store'),
                  ),
                ],
              ),
            ),
          );
        }
        return Theme(
          data: buildTheme(
            arabic: session.locale.languageCode == 'ar',
            storeId: path == '/' ? null : store,
          ),
          child: screen,
        );
      },
    );
  }
}

Widget _marketplaceButton(BuildContext context) => IconButton(
  key: const Key('store-switch'),
  tooltip: context.tr('Switch store'),
  icon: const Icon(Icons.apps_rounded),
  onPressed: () =>
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false),
);

class ShoppingShell extends StatefulWidget {
  const ShoppingShell({
    super.key,
    required this.cart,
    this.initialPage = -1,
    this.initialCategory,
  });
  final CartController cart;
  final int initialPage;
  final String? initialCategory;
  @override
  State<ShoppingShell> createState() => _ShoppingShellState();
}

class _ShoppingShellState extends State<ShoppingShell> {
  late int _page = widget.initialPage;
  void _navigate(int page) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _page = page);
  }

  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final equipment = cart.storeId == StoreId.equipment;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 76,
          titleSpacing: 12,
          title: InkWell(
            onTap: () => _navigate(-1),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(
                    equipment ? Icons.handyman_outlined : Icons.eco_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LText(
                      equipment
                          ? 'Equipment & Electronics'
                          : SessionScope.of(context).supermarketChain?.label ??
                                'Supermarket',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            IconButton(
              key: const Key('nav-settings'),
              tooltip: context.tr('Settings'),
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => _navigate(5),
            ),
            _marketplaceButton(context),
          ],
        ),
        body: SafeArea(
          top: false,
          child: _PageEntrance(
            key: ValueKey('${cart.storeId.name}:$_page'),
            child: switch (_page) {
              0 => ProductsScreen(
                cart: cart,
                initialCategory: widget.initialCategory,
              ),
              1 => ScannerScreen(cart: cart, onViewCart: () => _navigate(2)),
              2 => CartScreen(
                cart: cart,
                onBrowse: () => _navigate(0),
                onNewTrip: () => _navigate(-1),
              ),
              3 => ProductsScreen(cart: cart, savedOnly: true),
              4 => StoreMapScreen(products: cart.catalog.products),
              5 => SettingsScreen(storeId: cart.storeId),
              _ => HomeScreen(
                cart: cart,
                onShop: () => _navigate(0),
                onScan: () => _navigate(1),
                onMap: () => _navigate(4),
              ),
            },
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _page < 0 || _page > 4 ? 0 : _page,
          onDestinationSelected: _navigate,
          labelBehavior: MediaQuery.sizeOf(context).width < 360
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              key: const Key('nav-products'),
              icon: const Icon(Icons.storefront_outlined),
              label: context.tr('Products'),
            ),
            NavigationDestination(
              key: const Key('nav-scan'),
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: context.tr('Scan'),
            ),
            NavigationDestination(
              key: const Key('nav-cart'),
              icon: Badge(
                isLabelVisible: cart.totalQuantity > 0,
                label: Text('${cart.totalQuantity}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              label: context.tr('Cart'),
            ),
            NavigationDestination(
              key: const Key('nav-saved'),
              icon: const Icon(Icons.bookmark_border_rounded),
              label: context.tr('Saved'),
            ),
            NavigationDestination(
              key: const Key('nav-map'),
              icon: const Icon(Icons.map_outlined),
              label: context.tr('Map'),
            ),
          ],
        ),
      ),
    );
  }
}

/// New shoppers create their allergy profile before reaching the stores.
class _EntryGate extends StatelessWidget {
  const _EntryGate();
  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return session.guidedSetup && !session.profileSaved
        ? const ProfileScreen(firstRun: true)
        : const MarketplaceScreen();
  }
}

class _PageEntrance extends StatelessWidget {
  const _PageEntrance({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    child: child,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, 8 * (1 - value)),
        child: child,
      ),
    ),
  );
}
