import 'dart:io';
import 'dart:convert';

import 'package:smart_shopping_cart/data/retired_products.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_shopping_cart/app.dart';
import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/equipment_products.dart';
import 'package:smart_shopping_cart/data/store_layout.dart';
import 'package:smart_shopping_cart/l10n/app_strings.dart';
import 'package:smart_shopping_cart/models/product.dart';
import 'package:smart_shopping_cart/services/app_session.dart';
import 'package:smart_shopping_cart/services/auth_service.dart';
import 'package:smart_shopping_cart/services/cart_controller.dart';
import 'package:smart_shopping_cart/services/local_store.dart';
import 'package:smart_shopping_cart/services/product_catalog.dart';
import 'package:smart_shopping_cart/services/product_links.dart';
import 'package:smart_shopping_cart/services/qr_scan_service.dart';
import 'package:smart_shopping_cart/services/store_route_finder.dart';
import 'package:smart_shopping_cart/widgets/product_art.dart';

import 'widget_test.dart' show tapVisible;

void main() {
  final catalogs = [demoProducts, equipmentProducts];
  testWidgets(
    'Arabic equipment links show local images and disclose demo designs at 320 pixels',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = AppSession(
        store: MemoryStore(),
        auth: GuestAuthService(),
      );
      await session.setLanguage('ar');
      AppStrings.untranslated.clear();
      for (final product in equipmentProducts) {
        await tester.pumpWidget(
          SmartShoppingApp(
            key: ValueKey(product.id),
            session: session,
            initialRoute: ProductLinks.storePathFor(product.id),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(product.nameAr), findsOneWidget);
        expect(find.image(AssetImage(product.imageAsset!)), findsWidgets);
        if (product.isDemoIdentity) {
          expect(find.text('صورة توضيحية'), findsWidgets);
          expect(
            find.text(
              'معلومات تجريبية — ليست مواصفات من الشركة المصنّعة أو ضمانًا فعليًا.',
            ),
            findsOneWidget,
          );
          expect(find.text(product.demoReference!), findsOneWidget);
        }
        expect(find.byKey(Key('placeholder-${product.id}')), findsNothing);
        expect(find.byKey(const Key('details-find-in-store')), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      expect(
        AppStrings.untranslated,
        isEmpty,
        reason: AppStrings.untranslated.join('\n'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );
  test('every product has reviewed typed data, explicit gaps and safe image metadata', () {
    expect(catalogs.expand((c) => c).map((p) => p.id).toSet(), hasLength(14));
    for (final product in catalogs.expand((c) => c)) {
      expect(product.lastReviewed, '2026-11-28', reason: product.id);
      expect(product.nameAr, isNotEmpty);
      expect(product.variant, isNotEmpty);
      expect(product.verificationNotes, isNotEmpty);
      expect(product.isDemoPrice && product.isDemoAvailability, isTrue);
      expect(product.hasDisplayPhoto, isTrue, reason: product.id);
      expect(File(product.imageAsset!).existsSync(), isTrue);
      expect(product.imageAlt, isNotEmpty);
      expect(product.imageCredit?.licenseUrl, startsWith('https://'));
      expect(product.imageCredit?.author, isNotEmpty);
      if (product.isDemoIdentity) {
        expect(product.demoReference, product.equipmentData!.sku);
        expect(product.isIllustration, isTrue);
        expect(product.imageVerified, isFalse);
        expect(product.equipmentData!.verifiedFromManufacturer, isFalse);
        expect(product.sources.single.verifiedFields, [
          'Original catalog identity',
        ]);
      } else {
        expect(product.imageVerified, !product.isGeneratedVisual);
        expect(product.imageSourceUrl, startsWith('https://'));
        expect(product.unverifiedFields, isNotEmpty);
      }
      if (product.storeId == StoreId.supermarket) {
        expect(product.groceryData, isNotNull);
        expect(product.equipmentData, isNull);
        expect(product.groceryData!.expiryDate, isNull);
        expect(product.groceryData!.batchExpiryDate, isNull);
        expect(product.sources, isNotEmpty);
        for (final source in product.sources) {
          expect(Uri.parse(source.url).scheme, 'https');
          expect(source.verifiedFields, isNotEmpty);
        }
        expect(product.groceryData!.nutritionStatus, isNotEmpty);
        expect(product.groceryData!.nutritionFacts, isNotEmpty);
        expect(product.groceryData!.allergens, isNot('Not verified'));
        expect(product.groceryData!.possibleTraces, isNot('Not verified'));
        if (product.calories != null) {
          expect(product.nutritionBasis, isNotEmpty);
        }
      } else {
        expect(product.groceryData, isNull);
        expect(product.equipmentData, isNotNull);
        if (!product.isDemoIdentity) {
          expect(product.sources.length, greaterThanOrEqualTo(2));
        }
        expect(product.calories, isNull);
        final data = product.equipmentData!;
        for (final field in [
          data.dimensions,
          data.materials,
          data.compatibility,
          data.warranty,
          data.includedAccessories,
          data.safetyInstructions,
        ]) {
          expect(field, isNotEmpty, reason: product.id);
          expect(field, isNot(startsWith('Not provided')), reason: product.id);
        }
      }
    }
  });

  test('retired equipment is purged from original carts and saved items; v2 retains its separate identities', () async {
    final memory = MemoryStore();
    for (final version in ['v1', 'v3']) {
      final key = 'smartcart.cart.equipment.$version';
      final ids = [...retiredEquipment.keys, 'E006'];
      memory.values[key] = jsonEncode(
        ids.map((id) => {'id': id, 'quantity': 2}).toList(),
      );
      memory.values['$key.saved'] = jsonEncode(ids);
    }
    final cart = CartController(
      catalog: ProductCatalog(equipmentProducts),
      scanner: LocalQrScanService(),
      store: memory,
    );
    addTearDown(cart.dispose);
    await cart.saved;
    expect(cart.items.single.product.id, 'E006');
    expect(cart.savedProducts.single.id, 'E006');
    for (final id in retiredEquipment.keys) {
      expect(cart.catalog.findById(id), isNull);
      expect(equipmentFloorPlan.productLocations.containsKey(id), isFalse);
      expect(cart.catalog.findByQr('SMARTCART:$id'), isNull);
      for (final value in memory.values.values) {
        expect(value, isNot(contains(id)));
      }
    }
  });

  testWidgets(
    'both previously distributed URL forms explain every retired item',
    (tester) async {
      for (final entry in retiredEquipment.entries) {
        for (final path in [
          '/product/${entry.key}',
          '/equipment/product/${entry.key}',
        ]) {
          await tester.pumpWidget(
            SmartShoppingApp(key: ValueKey(path), initialRoute: path),
          );
          await tester.pumpAndSettle();
          expect(find.text(entry.value), findsOneWidget);
          expect(
            find.text(
              'This item has been removed from Equipment & Electronics.',
            ),
            findsOneWidget,
          );
          expect(find.text('Add to cart'), findsNothing);
        }
      }
    },
  );

  test('all 14 image assets are bundled and public permission is tracked independently', () {
    final products = [...demoProducts, ...equipmentProducts];
    final manifest = File('pubspec.yaml').readAsStringSync();
    final bundled = RegExp(r'- (assets/(?:products|review)/\S+)')
        .allMatches(manifest)
        .map((m) => m[1])
        .toSet();
    expect(bundled, products.map((p) => p.imageAsset).toSet());
    expect(products.every((p) => p.canPublishImage), isTrue);
    expect(
      products.where((p) => p.isGeneratedVisual).map((p) => p.id).toSet(),
      {'P004', 'E008', 'E009', 'E011'},
    );
    expect(products.where((p) => p.isIllustration).map((p) => p.id).toSet(), {
      'E001',
      'E006',
    });
    expect(
      products
          .where((p) => p.isGeneratedVisual)
          .map((p) => p.imageAsset)
          .toSet(),
      {
        'assets/products/ai-twix-twin-50g.jpg',
        'assets/products/ai-knipex-0301200.jpg',
        'assets/products/ai-knipex-7371180.jpg',
        'assets/products/ai-logitech-m185-grey.jpg',
      },
    );
    const suppliedPhotos = {
      'P001': 'assets/products/almarai-full-fat-1l-ar-front.jpg',
      'P002': 'assets/products/nadec-orange-13l-front.jpg',
      'P003': 'assets/products/berain-600ml-front.jpg',
      'P005': 'assets/products/doritos-nacho-cheese-48g-front.jpg',
    };
    for (final entry in suppliedPhotos.entries) {
      final product = products.singleWhere((p) => p.id == entry.key);
      expect(product.imageAsset, entry.value);
      expect(product.imageVerified, isTrue);
      expect(product.imageCredit?.use, ProductImageUse.licensedPhoto);
      expect(product.imageCredit?.licenseUrl, endsWith('#${product.id}'));
      expect(
        File('web/photo-credits.html').readAsStringSync(),
        contains('id="${product.id}"'),
      );
    }
    expect(bundled.where((p) => p!.startsWith('assets/review/')), isEmpty);
  });

  test('the five archived reference packshots match the first-version Git blobs byte for byte', () async {
    final result = await Process.run('git', [
      'hash-object',
      '--no-filters',
      for (final name in ['almarai', 'nadec', 'berain', 'twix', 'doritos'])
        'assets/products/$name.jpg',
    ]);
    expect(result.exitCode, 0);
    expect(const LineSplitter().convert(result.stdout.toString().trim()), [
      'fdd4f226e1bea15ab0d8056548799d839810ffd0', // Almarai 1 L
      'dc2888b66665efbaf60f9800624b3ced2b8381f9', // Nadec 1.3 L
      'a7b78cb685615a69ea41281bd2ab68a0ed34668d', // Berain 600 ml
      'fee75cba750d4b952abbb45f93bbb4ad0339d1d8', // Twix twin 50 g
      'c73b3a1a2585248210947a290ad8beb1c3fcf5df', // Doritos front 48 g
    ]);
  });

  testWidgets(
    'the grocery hero uses the three current bottle visuals and opens their store links',
    (tester) async {
      for (final width in [320.0, 1440.0]) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 960);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          SmartShoppingApp(key: ValueKey(width), initialRoute: '/supermarket'),
        );
        await tester.pumpAndSettle();
        final gallery = find.byKey(const Key('grocery-hero-gallery'));
        expect(gallery, findsOneWidget);
        for (final p in demoProducts.take(3)) {
          expect(
            find.descendant(
              of: gallery,
              matching: find.image(AssetImage(p.imageAsset!)),
            ),
            findsOneWidget,
          );
        }
        await tapVisible(tester, find.byKey(const Key('hero-P002')));
        expect(find.byKey(const Key('details-add')), findsOneWidget);
        expect(find.text('Nadec Orange Juice'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    },
  );

  test('verified nutrition sources expose their available panel values', () {
    expect(
      demoProducts[0].groceryData!.nutritionFacts,
      containsPair('Sodium', '129 mg'),
    );
    expect(
      demoProducts[0].groceryData!.nutritionFacts,
      containsPair('Calcium', '250.4 mg'),
    );
    expect(
      demoProducts[3].groceryData!.nutritionFacts,
      containsPair('Saturated fat', '3.4 g'),
    );
    expect(
      demoProducts[1].groceryData!.nutritionFacts,
      containsPair('Vitamin C', '30 mg'),
    );
    expect(demoProducts[1].nutritionBasis, 'per 100 ml');
    expect(
      demoProducts[2].groceryData!.nutritionFacts,
      containsPair('Calcium', '22 mg/L'),
    );
    expect(
      demoProducts[4].groceryData!.nutritionFacts,
      containsPair('Calories (kcal)', '154'),
    );
    expect(demoProducts[4].nutritionBasis, 'per 30 g');
  });

  testWidgets(
    'verified nutrition panels show all sourced facts on product details',
    (tester) async {
      final session = AppSession(
        store: MemoryStore(),
        auth: GuestAuthService(),
      );
      await tester.pumpWidget(
        SmartShoppingApp(session: session, initialRoute: '/product/P001'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saturated fat'), findsOneWidget);
      expect(find.text('750.5 IU'), findsOneWidget);
      expect(find.text('250.4 mg'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );

  test('legacy and store product QR URLs resolve only in the owning store', () {
    final links = ProductLinks(
      Uri.parse('https://smartcart-grad-2026-9f27.web.app'),
    );
    final grocery = ProductCatalog(demoProducts, links: links);
    final equipment = ProductCatalog(equipmentProducts, links: links);
    for (final product in catalogs.expand((c) => c)) {
      final own = product.storeId == StoreId.supermarket ? grocery : equipment;
      final other = product.storeId == StoreId.supermarket
          ? equipment
          : grocery;
      for (final url in [
        links.urlFor(product.id),
        links.storeUrlFor(product.id),
      ]) {
        expect(own.findByPublicQr(url), same(product));
        expect(other.findByPublicQr(url), isNull);
      }
    }
    for (final bad in [
      '/equipment/product/P001',
      '/supermarket/product/E001',
      '/equipment/product/E001?add=1',
      '/equipment/product/E001/extra',
    ]) {
      expect(ProductLinks.idFromPath(bad), isNull);
    }
    expect(
      () => ProductCatalog([...demoProducts, ...equipmentProducts]),
      throwsArgumentError,
    );
  });

  test(
    'saved products and carts persist independently with foreign IDs rejected',
    () async {
      final store = MemoryStore();
      store.values['smartcart.cart.equipment.v1'] =
          '[{"id":"E001","quantity":7}]';
      store.values['smartcart.cart.equipment.v2'] =
          '[{"id":"E001","quantity":2}]';
      store.values['smartcart.cart.equipment.v2.saved'] = '["E002"]';
      CartController make(List<Product> products) => CartController(
        catalog: ProductCatalog(products),
        scanner: LocalQrScanService(),
        store: store,
      );
      final grocery = make(demoProducts), equipment = make(equipmentProducts);
      expect(
        {for (final line in equipment.items) line.product.id: line.quantity},
        {'E001': 7, 'E008': 2},
      );
      grocery.toggleSaved(demoProducts.first);
      equipment.toggleSaved(equipmentProducts.last);
      grocery.add(demoProducts[1]);
      equipment.add(equipmentProducts[0]);
      expect(
        () => grocery.toggleSaved(equipmentProducts.first),
        throwsArgumentError,
      );
      expect(() => equipment.add(demoProducts.first), throwsArgumentError);
      await Future.wait([grocery.saved, equipment.saved]);
      grocery.dispose();
      equipment.dispose();
      final restoredGrocery = make(demoProducts),
          restoredEquipment = make(equipmentProducts);
      expect(restoredGrocery.savedProducts.map((p) => p.id), ['P001']);
      expect(restoredEquipment.savedProducts.map((p) => p.id), [
        'E009',
        'E006',
      ]);
      expect(restoredGrocery.items.single.product.id, 'P002');
      expect(
        {
          for (final line in restoredEquipment.items)
            line.product.id: line.quantity,
        },
        {'E001': 7, 'E008': 3},
      );
      restoredGrocery.dispose();
      restoredEquipment.dispose();
    },
  );

  test(
    'every shelf destination is reachable with clearance from all obstacles',
    () {
      expect(
        supermarketFloorPlan.shelves.first.bounds,
        isNot(equipmentFloorPlan.shelves.first.bounds),
      );
      for (final products in catalogs) {
        final layout = StoreLayout.forStore(products.first.storeId);
        expect(
          layout.productLocations.keys.toSet(),
          products.map((p) => p.id).toSet(),
        );
        for (final product in products) {
          final location = layout.productLocations[product.id]!;
          expect(location.department, product.category);
          expect(location.position, layout.nodes[location.approachNodeId]);
          final route = routeToProduct(product.id, storeId: product.storeId)!;
          expect(route.points.first, layout.nodes['entrance']);
          expect(route.points.last, location.position);
          expect(
            layout.obstacles.any(
              (r) => r.inflate(8).contains(location.position),
            ),
            isFalse,
          );
          for (var i = 1; i < route.points.length; i++) {
            expect(
              layout.isWalkableSegment(route.points[i - 1], route.points[i]),
              isTrue,
              reason: product.id,
            );
            expect(
              layout.connections[route.nodeIds[i - 1]],
              contains(route.nodeIds[i]),
            );
          }
        }
        for (final obstacle in layout.obstacles) {
          expect(
            layout.isWalkableSegment(
              obstacle.centerLeft - const Offset(20, 0),
              obstacle.centerRight + const Offset(20, 0),
            ),
            isFalse,
          );
          expect(
            layout.isWalkableSegment(
              obstacle.topLeft - const Offset(20, 20),
              obstacle.bottomRight + const Offset(20, 20),
            ),
            isFalse,
          );
          expect(
            layout.isWalkableSegment(obstacle.topLeft, obstacle.topRight),
            isFalse,
          );
        }
      }
      expect(routeToProduct('E001'), isNull);
      expect(routeToProduct('P001', storeId: StoreId.equipment), isNull);
    },
  );

  testWidgets('broken verified asset shows a localized load error', (
    tester,
  ) async {
    const broken = Product(
      id: 'E999',
      nameAr: 'مصباح',
      descriptionAr: '',
      barcode: 'broken',
      name: 'Lamp',
      brand: 'Demo',
      category: 'Electrical & lighting',
      size: '1 piece',
      priceHalalas: 0,
      description: '',
      shape: ProductShape.bag,
      color: 0xFF244C72,
      backgroundColor: 0xFFE7EDF6,
      artLabel: '',
      storeId: StoreId.equipment,
      imageAsset: 'assets/products/missing.jpg',
      imageVerified: true,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProductArt(product: broken)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Image unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'ar']) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(768, 1024),
      const Size(1440, 1000),
    ]) {
      testWidgets(
        'marketplace and both independent stores in $language at $size',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final session = AppSession(
            store: MemoryStore(),
            auth: GuestAuthService(),
          );
          await session.setLanguage(language);
          AppStrings.untranslated.clear();
          await tester.pumpWidget(SmartShoppingApp(session: session));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('nav-products')), findsNothing);
          for (final products in catalogs) {
            final product = products.first;
            await tapVisible(
              tester,
              find.byKey(Key('store-${product.storeId.name}')),
            );
            expect(find.byKey(const Key('start-shopping')), findsOneWidget);
            await tapVisible(tester, find.byKey(const Key('nav-products')));
            await tester.enterText(
              find.byType(TextField),
              product.storeId == StoreId.supermarket ? 'drill' : 'milk',
            );
            await tester.pumpAndSettle();
            expect(find.byKey(Key('product-${product.barcode}')), findsNothing);
            await tester.enterText(find.byType(TextField), '');
            await tester.pumpAndSettle();
            await tapVisible(tester, find.byKey(Key('save-${product.id}')));
            await tapVisible(tester, find.byKey(const Key('nav-saved')));
            expect(
              find.byKey(Key('product-${product.barcode}')),
              findsOneWidget,
            );
            await tapVisible(
              tester,
              find.byKey(Key('product-${product.barcode}')),
            );
            expect(
              find.byKey(
                Key(
                  product.storeId == StoreId.supermarket
                      ? 'equipment-specifications'
                      : 'grocery-allergy-details',
                ),
              ),
              findsNothing,
            );
            await tapVisible(
              tester,
              find.byKey(const Key('details-find-in-store')),
            );
            final painter =
                tester
                        .widget<CustomPaint>(
                          find.byKey(const Key('store-map-canvas')),
                        )
                        .painter
                    as dynamic;
            expect((painter.layout as StoreFloorPlan).storeId, product.storeId);
            expect(
              painter.route.points.last,
              StoreLayout.forStore(product.storeId)
                  .productLocations[product.id]!
                  .position,
            );
            await tapVisible(tester, find.byType(BackButton));
            await tapVisible(
              tester,
              find.byKey(const Key('details-store-selector')),
            );
            expect(find.byKey(const Key('nav-cart')), findsNothing);
          }
          expect(
            AppStrings.untranslated,
            isEmpty,
            reason: AppStrings.untranslated.join('\n'),
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          session.dispose();
        },
      );
    }
  }

  testWidgets(
    'reduced motion renders completed route and Arabic leaves physical map unchanged',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final session = AppSession(
        store: MemoryStore(),
        auth: GuestAuthService(),
      );
      await tester.pumpWidget(
        SmartShoppingApp(
          session: session,
          initialRoute: '/equipment/product/E006',
        ),
      );
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('details-find-in-store')));
      dynamic painter() => tester
          .widget<CustomPaint>(find.byKey(const Key('store-map-canvas')))
          .painter;
      final before = painter().route.points;
      expect(painter().routeProgress, 1.0);
      final transform = tester
          .widget<InteractiveViewer>(find.byKey(const Key('store-map-view')))
          .transformationController!
          .value
          .clone();
      await session.setLanguage('ar');
      await tester.pumpAndSettle();
      expect(painter().route.points, before);
      expect(
        tester
            .widget<InteractiveViewer>(find.byKey(const Key('store-map-view')))
            .transformationController!
            .value,
        transform,
      );
      expect(painter().routeProgress, 1.0);
      await tapVisible(tester, find.byKey(const Key('route-replay')));
      expect(painter().routeProgress, 1.0);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      session.dispose();
    },
  );
}
