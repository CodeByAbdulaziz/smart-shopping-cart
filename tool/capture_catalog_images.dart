import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/retired_products.dart';
import 'package:smart_shopping_cart/data/equipment_products.dart';
import 'package:smart_shopping_cart/models/product.dart';

import 'browser_session.dart';

const hosted = bool.fromEnvironment('VERIFY_HOSTED');
const origin = hosted
    ? 'https://smartcart-grad-2026-9f27.web.app'
    : 'http://localhost:8080';
const galleryFolder = hosted ? 'image-audit/hosted' : 'image-audit';
const output = 'build/verification/$galleryFolder';

Future<void> captureCard(
  BrowserSession browser,
  Product product,
  int width,
  int height,
  String size,
) async {
  final selector = '[flt-semantics-identifier="catalog-card-${product.id}"]';
  final selectorJs = jsonEncode(selector);
  for (var attempt = 0; attempt < 35; attempt++) {
    final rect = await browser.js('''(() => {
      const el = document.querySelector($selectorJs);
      if (!el) return null;
      const rect = el.getBoundingClientRect();
      const buttons = Array.from(el.querySelectorAll('[role=button]'));
      const add = buttons.find(b => (b.innerText + b.getAttribute('aria-label')).includes('Add to cart'));
      const buttonRect = add?.getBoundingClientRect();
      const scrollport = el.parentElement.getBoundingClientRect();
      const labels = Array.from(el.querySelectorAll('[aria-label]'), node => node.getAttribute('aria-label'));
      const readable = [el.textContent, ...labels].join(' ').includes(${jsonEncode(product.name)});
      return {x:rect.x,y:rect.y,w:rect.width,h:rect.height,
        full:!!(readable && buttonRect && buttonRect.height >= 30 && rect.top > scrollport.top + 1 && rect.bottom < scrollport.bottom - 1 && rect.bottom >= buttonRect.bottom + 7)};
    })()''');
    final top = rect?['y'] as num?;
    final cardHeight = rect?['h'] as num?;
    if (top != null &&
        cardHeight != null &&
        rect['full'] == true &&
        top > 65 &&
        top + cardHeight <= height - 74) {
      await browser.expectText(product.name);
      await checkPhoto(browser, product);
      final x = (rect['x'] as num).floor();
      final y = top.floor();
      final shot = await browser.call('Page.captureScreenshot', {
        'format': 'png',
        'clip': {
          'x': x,
          'y': y,
          'width': (rect['w'] as num).ceil(),
          'height': cardHeight.ceil(),
          'scale': 1,
        },
      });
      await File('$output/${product.id}-$size.png')
          .writeAsBytes(base64Decode(shot['data'] as String));
      return;
    }
    final delta = top == null
        ? height ~/ 2
        : (top - 135).clamp(-height / 2, height / 2).round();
    await browser.call('Input.dispatchMouseEvent', {
      'type': 'mouseWheel',
      'x': width ~/ 2,
      'y': height ~/ 2,
      'deltaX': 0,
      'deltaY': delta,
    });
    await browser.settle(300);
  }
  throw StateError('Could not frame ${product.id} at $width');
}

Future<void> saveCardSheet(
  String store,
  String size,
  List<Product> products,
) async {
  final cards = <img.Image>[];
  for (final p in products) {
    final bytes = await File('$output/${p.id}-$size.png').readAsBytes();
    cards.add(img.decodePng(bytes)!);
  }
  const gap = 12;
  final columns = math.min(5, cards.length);
  final width = cards.map((c) => c.width).reduce(math.max);
  final height = cards.map((c) => c.height).reduce(math.max);
  final sheet = img.Image(
    width: columns * (width + gap) + gap,
    height: (cards.length / columns).ceil() * (height + gap) + gap,
  );
  img.fill(sheet, color: img.ColorRgb8(246, 246, 242));
  for (var i = 0; i < cards.length; i++) {
    img.compositeImage(
      sheet,
      cards[i],
      dstX: gap + i % columns * (width + gap),
      dstY: gap + i ~/ columns * (height + gap),
    );
  }
  await File('$output/$store-all-cards-$size.png')
      .writeAsBytes(img.encodePng(sheet));
}

Future<void> checkPhoto(BrowserSession browser, Product product) async {
  final src = '/assets/${product.imageAsset}';
  await browser.expectText(product.imageAlt!);
  if (product.isIllustration) await browser.expectText('Illustrative image');
  await browser.expectText('Image unavailable', present: false);
  final decoded = await browser.js('''(async () => {
    const img = new Image(); img.src = ${jsonEncode(src)}; await img.decode();
    return img.naturalWidth > 200 && img.naturalHeight > 80;
  })()''');
  if (decoded != true) throw StateError('Invalid photo for ${product.id}');
}

Future<void> captureSection(
  BrowserSession browser,
  Product product,
  String section,
  String size,
  int width,
  int height,
) async {
  final selector = jsonEncode(
    '[flt-semantics-identifier="product-section-$section"]',
  );
  for (var attempt = 0; attempt < 35; attempt++) {
    final top = await browser.js(
      'document.querySelector($selector)?.getBoundingClientRect().top',
    );
    if (top is num && top >= 65 && top <= 145) {
      final evidence = switch (section) {
        'package' => 'Ingredients',
        'nutrition' => product.groceryData!.nutritionFacts.keys.first,
        _ => product.equipmentData!.sku,
      };
      await browser.expectText(evidence);
      await browser.screenshot('$galleryFolder/${product.id}-$section-$size');
      return;
    }
    final delta = top is num
        ? (top - 90).clamp(-height * .5, height * .5).round()
        : height ~/ 2;
    await browser.call('Input.dispatchMouseEvent', {
      'type': 'mouseWheel',
      'x': (width * .65).round(),
      'y': height ~/ 2,
      'deltaX': 0,
      'deltaY': delta,
    });
    await browser.settle(275);
  }
  throw StateError('Could not frame ${product.id} $section at $width');
}

Future<void> main() async {
  await Directory(output).create(recursive: true);
  final browser = await BrowserSession.connect();
  try {
    await browser.clearStorage(origin);
    if (hosted) {
      final http = HttpClient();
      try {
        for (final p in [...demoProducts, ...equipmentProducts]) {
          final asset = p.imageAsset!;
          final response = await (await http.getUrl(
            Uri.parse('$origin/assets/$asset'),
          )).close();
          final downloaded = await response.fold(
            <int>[],
            (bytes, chunk) => bytes..addAll(chunk),
          );
          final local = await File('build/web/assets/$asset').readAsBytes();
          if (response.statusCode != 200 ||
              downloaded.length != local.length ||
              local.asMap().entries.any(
                (entry) => downloaded[entry.key] != entry.value,
              )) {
            throw StateError(
              'Hosted file differs from the reviewed release: $asset',
            );
          }
        }
      } finally {
        http.close();
      }
    }
    for (final (width, height, size) in [
      (390, 844, 'mobile'),
      (1440, 960, 'desktop'),
    ]) {
      await browser.viewport(width, height);
      await browser.load('$origin/supermarket');
      for (final bottle in demoProducts.take(3)) {
        await checkPhoto(browser, bottle);
      }
      await browser.screenshot('$galleryFolder/supermarket-hero-$size');
      for (final (store, products) in [
        ('supermarket', demoProducts),
        ('equipment', equipmentProducts),
      ]) {
        await browser.load('$origin/$store/products');
        await browser.screenshot('$galleryFolder/$store-$size');
        for (final product in products) {
          await captureCard(browser, product, width, height, size);
        }
        await saveCardSheet(store, size, products);
      }
      for (final p in [...demoProducts, ...equipmentProducts]) {
        await browser.load('$origin/product/${p.id}');
        await browser.expectText(p.name);
        await checkPhoto(browser, p);
        await browser.screenshot('$galleryFolder/${p.id}-detail-$size');
        for (final section
            in p.groceryData == null ? ['specs'] : ['package', 'nutrition']) {
          await captureSection(browser, p, section, size, width, height);
        }
      }
    }
    for (final e in retiredEquipment.entries) {
      for (final path in ['/product/${e.key}', '/equipment/product/${e.key}']) {
        await browser.load('$origin$path');
        await browser.expectText(e.value);
        await browser.expectText(
          'This item has been removed from Equipment & Electronics.',
        );
        await browser.expectText('Add to cart', present: false);
      }
    }
    final gallery = StringBuffer(
      '''<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>SmartCart image review</title>
<style>body{font:16px system-ui;color:#172a23;background:#f7f6f1;max-width:1250px;margin:auto;padding:24px}h1,h2{line-height:1.12}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(230px,100%),1fr));gap:20px}article{background:white;border:1px solid #d9ded8;padding:14px;border-radius:12px}img{width:auto;height:auto;max-width:100%;display:block;margin:8px auto}a{color:#195f52}p{line-height:1.55}nav{display:flex;gap:20px}article h3{font-size:16px}</style>
<h1>SmartCart image review</h1><p>${hosted ? 'Public Firebase Hosting' : 'Local release build'} · 29 November 2026 · 390 × 844 and 1440 × 960</p>
<nav><a href="#mobile">Mobile</a><a href="#desktop">Desktop</a></nav>''',
    );
    const escape = HtmlEscape();
    for (final size in ['mobile', 'desktop']) {
      gallery.write('<h2 id="$size">$size</h2>');
      gallery.write(
        '<p><a href="supermarket-hero-$size.png">Supermarket homepage</a> · <a href="supermarket-$size.png">Supermarket catalog</a> · <a href="equipment-$size.png">Equipment catalog</a></p>',
      );
      for (final (store, products) in [
        ('Supermarket', demoProducts),
        ('Equipment &amp; Electronics', equipmentProducts),
      ]) {
        final slug = store == 'Supermarket' ? 'supermarket' : 'equipment';
        gallery.write(
          '<h3>$store</h3><p><a href="$slug-all-cards-$size.png">All $store cards in one image</a></p><section>',
        );
        for (final p in products) {
          final title = escape.convert(p.name);
          final file = '${p.id}-$size.png';
          gallery.write(
            '<article><h3>${p.id} · $title</h3><a href="$file"><img loading="lazy" src="$file" alt="$title card, $size"></a></article>',
          );
        }
        gallery.write('</section>');
      }
      gallery.write('<h3>Product details</h3><section>');
      for (final p in [...demoProducts, ...equipmentProducts]) {
        final id = p.id;
        final title = escape.convert(p.name);
        final file = '$id-detail-$size.png';
        final fields = p.groceryData == null
            ? '<a href="$id-specs-$size.png">Specifications</a>'
            : '<a href="$id-package-$size.png">Allergy and package information</a> · <a href="$id-nutrition-$size.png">A look inside</a>';
        gallery.write(
          '<article><h3>$title</h3><a href="$file"><img loading="lazy" src="$file" alt="$title details, $size"></a><p>$fields</p></article>',
        );
      }
      gallery.write('</section>');
    }
    await File('$output/index.html').writeAsString(gallery.toString());
    if (browser.errors.isNotEmpty) throw StateError(jsonEncode(browser.errors));
    stdout.writeln(
      'Captured all 14 cards and all 14 details on desktop and mobile.',
    );
  } finally {
    await browser.close();
  }
}
