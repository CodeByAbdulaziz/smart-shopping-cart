import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_cart/app.dart';
import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/l10n/app_strings.dart';
import 'package:smart_shopping_cart/services/app_session.dart';
import 'package:smart_shopping_cart/services/auth_service.dart';
import 'package:smart_shopping_cart/services/cart_controller.dart';
import 'package:smart_shopping_cart/services/local_store.dart';
import 'package:smart_shopping_cart/services/product_catalog.dart';
import 'package:smart_shopping_cart/services/qr_scan_service.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets(
    'a direct product URL opens its route without changing the cart',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cart = CartController(
        catalog: ProductCatalog(demoProducts),
        scanner: LocalQrScanService(),
      )..add(demoProducts[2]);
      final session = AppSession(
        store: MemoryStore(),
        auth: GuestAuthService(),
      );
      addTearDown(cart.dispose);
      addTearDown(session.dispose);
      AppStrings.untranslated.clear();
      await tester.pumpWidget(
        SmartShoppingApp(
          controller: cart,
          session: session,
          initialRoute: '/product/P002',
        ),
      );
      await tester.pumpAndSettle();
      expect(cart.totalQuantity, 1);
      expect(cart.quantityOf(demoProducts[2]), 1);
      expect(cart.quantityOf(demoProducts[1]), 0);
      await tapVisible(tester, find.byKey(const Key('details-find-in-store')));
      expect(find.text('Nadec Orange Juice'), findsWidgets);
      expect(find.text('Aisle 3'), findsOneWidget);
      expect(find.text('Shelf 2'), findsOneWidget);
      expect(find.byKey(const Key('store-map-canvas')), findsOneWidget);
      expect(cart.totalQuantity, 1);
      expect(cart.quantityOf(demoProducts[2]), 1);
      expect(cart.quantityOf(demoProducts[1]), 0);
      expect(AppStrings.untranslated, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('details-find-in-store')), findsOneWidget);
      expect(cart.totalQuantity, 1);
      expect(cart.quantityOf(demoProducts[2]), 1);
    },
  );

  testWidgets('the map switches products and exposes playback controls', (
    tester,
  ) async {
    final cart = CartController(
      catalog: ProductCatalog(demoProducts),
      scanner: LocalQrScanService(),
    );
    addTearDown(cart.dispose);
    await tester.pumpWidget(
      SmartShoppingApp(controller: cart, initialRoute: '/supermarket'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('nav-map')));
    await tester.tap(find.byKey(const Key('map-product-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doritos Chips').last);
    await tester.pump();
    expect(find.text('Aisle 4'), findsOneWidget);
    expect(find.text('Shelf 2'), findsOneWidget);
    expect(find.byKey(const Key('route-play-pause')), findsOneWidget);
    expect(find.byKey(const Key('route-replay')), findsOneWidget);
    final playPause = find.byKey(const Key('route-play-pause'));
    await tester.ensureVisible(playPause);
    await tester.pumpAndSettle();
    await tester.tap(playPause);
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    await tester.tap(playPause);
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('route-replay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('route-replay')));
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    final map = find.byKey(const Key('store-map-view'));
    final initialScale = tester
        .widget<InteractiveViewer>(map)
        .transformationController!
        .value
        .storage[0]
        .abs();
    final zoomIn = find.byTooltip('Zoom in');
    await tester.ensureVisible(zoomIn);
    await tester.pumpAndSettle();
    await tester.tap(zoomIn);
    await tester.pump();
    final zoomedScale = tester
        .widget<InteractiveViewer>(map)
        .transformationController!
        .value
        .storage[0]
        .abs();
    expect(zoomedScale, greaterThan(initialScale));
    final resetView = find.byTooltip('Reset view');
    await tester.ensureVisible(resetView);
    await tester.pumpAndSettle();
    await tester.tap(resetView);
    await tester.pump();
    expect(
      tester
          .widget<InteractiveViewer>(map)
          .transformationController!
          .value
          .storage[0]
          .abs(),
      closeTo(initialScale, 0.001),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('map labels and controls localize at phone and desktop widths', (
    tester,
  ) async {
    for (final size in [const Size(320, 640), const Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      final session = AppSession(
        store: MemoryStore(),
        auth: GuestAuthService(),
      );
      final cart = CartController(
        catalog: ProductCatalog(demoProducts),
        scanner: LocalQrScanService(),
      );
      await tester.pumpWidget(
        SmartShoppingApp(
          controller: cart,
          session: session,
          initialRoute: '/product/P001',
        ),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('details-find-in-store')));
      expect(find.text('Demo store layout'), findsOneWidget);
      await session.setLanguage('ar');
      await tester.pumpAndSettle();
      expect(find.text('خريطة المتجر'), findsOneWidget);
      expect(find.text('مخطط المتجر التجريبي'), findsOneWidget);
      expect(
        Directionality.of(
          tester.element(find.byKey(const Key('store-map-canvas'))),
        ),
        TextDirection.rtl,
      );
      await session.setLanguage('en');
      await tester.pumpAndSettle();
      expect(find.text('Demo store layout'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      cart.dispose();
      session.dispose();
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
