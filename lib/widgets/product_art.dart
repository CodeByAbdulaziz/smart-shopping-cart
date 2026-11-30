import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/product.dart';

class ProductArt extends StatelessWidget {
  const ProductArt({super.key, required this.product, this.height = 160});
  final Product product;
  final double height;

  @override
  Widget build(BuildContext context) {
    final alt = context.tr(product.imageAlt ?? product.name);
    final asset = product.imageAsset;
    final compact = height < 90;
    final image = asset == null
        ? const Center(child: LText('Image unavailable'))
        : Image.asset(
            asset,
            fit: BoxFit.contain,
            width: double.infinity,
            semanticLabel: alt,
            errorBuilder: (_, _, _) => const Center(
              child: LText('Image unavailable', textAlign: TextAlign.center),
            ),
          );
    final frame = product.imageFrame;
    final framedImage = frame == null
        ? image
        : FittedBox(
            fit: BoxFit.contain,
            child: ClipRect(
              child: Align(
                widthFactor: frame.width,
                heightFactor: frame.height,
                child: SizedBox.square(dimension: 768, child: image),
              ),
            ),
          );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(compact ? 2 : 5),
                child: framedImage,
              ),
            ),
            if (product.isIllustration)
              Container(
                color: const Color(0xFFEDF2F6),
                padding: EdgeInsets.symmetric(
                  horizontal: 3,
                  vertical: compact ? 1 : 3,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LText(
                    'Illustrative image',
                    style: TextStyle(
                      fontSize: compact ? 10 : 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF354C60),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
