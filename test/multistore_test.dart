import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_cart/app.dart';
import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/equipment_products.dart';
import 'package:smart_shopping_cart/l10n/app_strings.dart';
import 'package:smart_shopping_cart/models/product.dart';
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
  testWidgets('equipment category filter stays compact at 320 pixels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SmartShoppingApp(initialRoute: '/equipment/products'),
    );
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('compact-category-filter')));
    await tapVisible(tester, find.text('Development boards').last);
    expect(find.text('3 equipment items'), findsOneWidget);
    expect(find.byKey(const Key('product-SC-E001')), findsNothing);
  });

  testWidgets('landing selects the equipment store and can switch back', (
    tester,
  ) async {
    await tester.pumpWidget(const SmartShoppingApp());
    await tapVisible(tester, find.byKey(const Key('store-equipment')));
    await tapVisible(tester, find.byKey(const Key('nav-products')));
    expect(find.text('Equipment for everyday projects'), findsOneWidget);
    expect(find.byKey(const Key('product-SC-E001')), findsOneWidget);
    await tapVisible(
      tester,
      find.widgetWithText(ChoiceChip, 'Development boards'),
    );
    expect(find.text('3 equipment items'), findsOneWidget);
    expect(find.byKey(const Key('product-SC-E001')), findsNothing);

    await tapVisible(tester, find.byKey(const Key('nav-cart')));
    expect(find.text('Your cart is feeling light'), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('store-switch')));

    await tapVisible(tester, find.byKey(const Key('store-supermarket')));
    await tapVisible(tester, find.byKey(const Key('nav-products')));
    expect(find.text('5 essentials to explore'), findsOneWidget);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Snacks'));
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Chocolate bars'));
    expect(find.text('1 essentials to explore'), findsOneWidget);
    expect(find.text('Twix Chocolate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('canonical equipment product URL opens the equipment details', (
    tester,
  ) async {
    await tester.pumpWidget(
      const SmartShoppingApp(initialRoute: '/product/E008'),
    );
    await tester.pumpAndSettle();
    expect(find.text(equipmentProducts.first.name), findsOneWidget);
    expect(find.text('Specifications'), findsOneWidget);
    expect(find.text(equipmentProducts.first.equipmentData!.sku), findsWidgets);
    expect(find.text('Cutting capacity'), findsOneWidget);
    expect(find.text('Warranty'), findsOneWidget);
    expect(find.text('Safety instructions'), findsOneWidget);
    expect(find.text('http://localhost:8080/product/E008'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supermarket detail highlights expiry and allergen data', (
    tester,
  ) async {
    await tester.pumpWidget(
      const SmartShoppingApp(initialRoute: '/product/P001'),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('grocery-allergy-details')), findsOneWidget);
    expect(find.text('Batch expiry'), findsOneWidget);
    expect(find.text('Allergens'), findsOneWidget);
    expect(find.text('Possible traces'), findsOneWidget);
    expect(
      find.textContaining(
        'Spinneys lists milk but does not give a precautionary trace statement',
      ),
      findsOneWidget,
    );
    expect(find.text('Not verified'), findsNothing);
    expect(
      find.textContaining('Always check the physical package label'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'store carts remain separated in memory and local persistence',
    () async {
      final store = MemoryStore();
      CartController makeCart(List<Product> products) => CartController(
        catalog: ProductCatalog(products),
        scanner: LocalQrScanService(),
        store: store,
      );
      final groceryCart = makeCart(demoProducts);
      final equipmentCart = makeCart(equipmentProducts);
      groceryCart.add(demoProducts.first);
      equipmentCart.add(equipmentProducts.first);
      expect(groceryCart.totalHalalas, 650);
      expect(equipmentCart.totalHalalas, equipmentProducts.first.priceHalalas);
      expect(
        () => groceryCart.add(equipmentProducts.first),
        throwsArgumentError,
      );
      await Future.wait([groceryCart.saved, equipmentCart.saved]);
      expect(store.values['smartcart.cart.v1'], contains('"P001"'));
      expect(store.values['smartcart.cart.equipment.v3'], contains('"E008"'));
      groceryCart.dispose();
      equipmentCart.dispose();

      final restoredGroceries = makeCart(demoProducts);
      final restoredEquipment = makeCart(equipmentProducts);
      expect(restoredGroceries.totalQuantity, 1);
      expect(restoredEquipment.totalQuantity, 1);
      expect(
        restoredGroceries.items.single.product.storeId,
        StoreId.supermarket,
      );
      expect(restoredEquipment.items.single.product.storeId, StoreId.equipment);
      restoredGroceries.dispose();
      restoredEquipment.dispose();
    },
  );

  testWidgets('equipment catalog and selector remain usable in Arabic RTL', (
    tester,
  ) async {
    AppStrings.untranslated.clear();
    final store = MemoryStore();
    final session = AppSession(store: store, auth: GuestAuthService());
    await session.setLanguage('ar');
    await tester.pumpWidget(SmartShoppingApp(session: session));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const Key('store-equipment')));
    await tapVisible(tester, find.byKey(const Key('nav-products')));
    expect(find.text('معدات لمشاريعك اليومية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(const Key('nav-products')))),
      TextDirection.rtl,
    );
    expect(
      AppStrings.untranslated,
      isEmpty,
      reason: AppStrings.untranslated.join('\n'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    session.dispose();
  });

  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(768, 1024),
    const Size(1440, 1000),
  ]) {
    testWidgets('store picker and equipment catalog fit at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const SmartShoppingApp());
      await tapVisible(tester, find.byKey(const Key('store-equipment')));
      await tapVisible(tester, find.byKey(const Key('nav-products')));
      expect(find.text('Equipment for everyday projects'), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('catalog-filters')));
      expect(find.byKey(const Key('price-filter')), findsOneWidget);
      await tapVisible(tester, find.byKey(const Key('product-SC-E001')));
      expect(find.text('Specifications'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
