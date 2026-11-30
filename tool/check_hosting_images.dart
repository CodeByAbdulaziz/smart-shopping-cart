import 'dart:io';

import 'package:smart_shopping_cart/data/demo_products.dart';
import 'package:smart_shopping_cart/data/equipment_products.dart';

/// Firebase runs this against the exact release directory before uploading.
Future<void> main() async {
  final problems = <String>[];
  final assets = Directory('build/web/assets');
  final bundlePaths = <String>{};
  for (final product in [...demoProducts, ...equipmentProducts]) {
    final path = product.imageAsset;
    final credit = product.imageCredit;
    if (path == null || credit == null || product.imageAlt == null) {
      problems.add(
        '${product.id} ${product.name} has incomplete image metadata.',
      );
      continue;
    }
    bundlePaths.add(path);
    if (!product.canPublishImage ||
        credit.author.isEmpty ||
        credit.license.isEmpty ||
        !credit.licenseUrl.startsWith('https://') ||
        (!product.isIllustration && product.imageSourceUrl == null)) {
      problems.add(
        '${product.id} ${product.name} ($path) requires public reuse permission. ${credit.licenseUrl}',
      );
    }
    final source = File(path);
    final bundled = File('${assets.path}/$path');
    if (!await bundled.exists() || !await source.exists()) {
      problems.add(
        '${product.id} image missing from source or release. Rebuild the local release.',
      );
    } else {
      final original = await source.readAsBytes();
      final published = await bundled.readAsBytes();
      if (original.length != published.length ||
          original.asMap().entries.any((e) => published[e.key] != e.value)) {
        problems.add(
          '${product.id} built image differs from the reviewed source.',
        );
      }
    }
  }
  for (final folder in ['assets/products', 'assets/review']) {
    final directory = Directory('${assets.path}/$folder');
    if (!await directory.exists()) continue;
    await for (final file
        in directory.list(recursive: true).where((f) => f is File)) {
      final path = file.path
          .substring(assets.path.length + 1)
          .replaceAll('\\', '/');
      if (!bundlePaths.contains(path)) {
        problems.add('Unreviewed product asset: $path');
      }
    }
  }
  if (problems.isNotEmpty) {
    stderr.writeln('Hosting image review blocked:\n${problems.join('\n')}');
    exitCode = 1;
  } else {
    stdout.writeln(
      'Verified the release bundle and image permissions for ${bundlePaths.length} catalog assets.',
    );
  }
}
