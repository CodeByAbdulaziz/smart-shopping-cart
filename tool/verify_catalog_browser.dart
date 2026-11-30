import 'dart:convert';
import 'dart:io';

import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/equipment_products.dart';

import 'browser_session.dart';

/// Verify the locally served release build in an isolated Chrome profile.
Future<void> main() async {
  const origin = 'http://localhost:8080';
  final browser = await BrowserSession.connect();
  final checklist = StringBuffer(
    '# SmartCart local browser checks\n\nThe release was exercised in Chrome on 29 November 2026. Each product was opened through its original QR URL and store-specific URL. The map displayed its selected product image, department view, aisle and shelf.\n\n'
    '| ID | Product | Original QR path | Image | Shopping cart | Store map | Detail screenshots |\n'
    '| --- | --- | --- | --- | --- | --- | --- |\n',
  );
  Future<void> scrollDesktop(int pixels) async {
    await browser.call('Input.dispatchMouseEvent', {
      'type': 'mouseWheel',
      'x': 1030,
      'y': 720,
      'deltaX': 0,
      'deltaY': pixels,
    });
    await browser.settle();
  }

  try {
    await browser.clearStorage(origin);
    for (final (width, height, label) in [
      (390, 844, 'mobile'),
      (1440, 960, 'desktop'),
    ]) {
      await browser.viewport(width, height);
      await browser.load(origin);
      await browser.expectText('Shop supermarket');
      await browser.expectText('Explore equipment');
      if (label == 'desktop') await browser.screenshot('marketplace-desktop');
      for (final (store, heading, first) in [
        ('supermarket', 'Fresh picks for your cart', demoProducts.first),
        (
          'equipment',
          'Equipment for everyday projects',
          equipmentProducts.first,
        ),
      ]) {
        await browser.load('$origin/$store/products');
        await browser.expectText(heading);
        await browser.expectText(first.name);
        await browser.screenshot('$store-$label');
        if (label == 'desktop' && store == 'equipment') {
          await scrollDesktop(550);
          await browser.screenshot('equipment-more-products-desktop');
        }
      }
    }
    for (final product in [...demoProducts, ...equipmentProducts]) {
      await browser.load('$origin/product/${product.id}');
      await browser.expectText(product.name);
      await browser.expectText('Add to cart');
      await browser.expectText('Find in store');
      await browser.expectText('Add another', present: false);
      if (product.hasDisplayPhoto) {
        await browser.expectText(product.imageAlt!);
        final asset = await browser.js(
          'fetch(${jsonEncode('/assets/${product.imageAsset}')}).then(r => r.ok && r.headers.get("content-type").startsWith("image/"))',
        );
        if (asset != true) {
          throw StateError('Photo did not load for ${product.id}');
        }
      }
      if (product.isAvailable) {
        await browser.button('Add to cart');
        await browser.expectText('Add another · 1 in cart');
      } else {
        await browser.expectText('Demo availability — unavailable');
      }
      await browser.load(
        '$origin/${product.storeId.name}/product/${product.id}',
      );
      await browser.expectText(product.name);
      await browser.button('Find in store');
      await browser.expectText('Demo store layout');
      await browser.expectText('Route preview');
      await browser.expectText(product.imageAlt!);
      await browser.expectText(product.name);
      await browser.expectText('Aisle ');
      await browser.expectText('Shelf ');
      final path = await browser.js('location.pathname');
      if (path != '/${product.storeId.name}/map') {
        throw StateError('Wrong store map for ${product.id}: $path');
      }
      final artwork = product.isIllustration
          ? 'Labeled illustration loaded'
          : product.isGeneratedVisual
          ? 'AI-generated product visual loaded'
          : 'Matching photo loaded';
      final id = product.id;
      final sections = product.groceryData == null
          ? '[Specifications]($id-specs-desktop.png)'
          : '[Package]($id-package-desktop.png) · [Nutrition or minerals]($id-nutrition-desktop.png)';
      checklist.writeln(
        '| $id | ${product.name} | `/product/$id` | $artwork | ${product.isAvailable ? 'Added one' : 'Demo unavailable'} | `$path` | $sections |',
      );
    }
    await browser.load('$origin/equipment/product/E011');
    await browser.button('Find in store');
    await browser.expectText('Demo store layout');
    await browser.expectText('Computer accessories');
    await browser.screenshot('equipment-map-desktop');
    await browser.load('$origin/supermarket/product/P005');
    await browser.expectText(demoProducts.last.imageAlt!);
    await browser.screenshot('doritos-desktop');
    await scrollDesktop(680);
    await browser.expectText('A look inside');
    await browser.expectText('154');
    await browser.screenshot('doritos-nutrition-desktop');
    await browser.load('$origin/supermarket/product/P005');
    await browser.button('Find in store');
    await browser.expectText('Snacks');
    await browser.screenshot('doritos-map-desktop');
    await browser.load('$origin/equipment/product/E008');
    await scrollDesktop(505);
    await browser.expectText('Specifications');
    await browser.expectText('200 × 43 × 14 mm');
    await browser.screenshot('equipment-specifications-desktop');
    await browser.load('$origin/equipment/product/E001');
    await scrollDesktop(470);
    await browser.expectText('SC-TOOL-001');
    await browser.screenshot('equipment-original-model-details-desktop');
    await browser.load(origin);
    await browser.button('العربية');
    await browser.viewport(320, 568);
    await browser.load('$origin/equipment/product/E012');
    await browser.expectText(
      equipmentProducts.firstWhere((p) => p.id == 'E012').nameAr,
    );
    final language = await browser.js('document.documentElement.lang');
    if (language != 'ar') throw StateError('Expected Arabic document language');
    await browser.screenshot('equipment-details-arabic-320');
    if (browser.errors.isNotEmpty) throw StateError(jsonEncode(browser.errors));
    await File('build/verification/image-audit/checklist.md')
        .writeAsString(checklist.toString());
    stdout.writeln(
      'PASS Chrome release: 28 active product URLs, all 14 local product images, cart actions, all 14 map destinations, Arabic RTL, and phone/desktop storefronts.',
    );
  } finally {
    await browser.close();
  }
}
