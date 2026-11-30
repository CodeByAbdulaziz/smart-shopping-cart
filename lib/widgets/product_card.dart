import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/app_session.dart';
import 'app_theme.dart';
import 'product_art.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onOpen,
    required this.onAdd,
    this.onSave,
    this.saved = false,
  });
  final Product product;
  final VoidCallback onOpen;
  final VoidCallback onAdd;
  final VoidCallback? onSave;
  final bool saved;
  Color get _accent =>
      product.storeId == StoreId.equipment ? const Color(0xFF244C72) : forest;
  @override
  Widget build(BuildContext context) => Semantics(
    identifier: 'catalog-card-${product.id}',
    container: true,
    explicitChildNodes: true,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          product.storeId == StoreId.equipment ? 14 : 22,
        ),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: Key('product-${product.barcode}'),
            onTap: onOpen,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.hasDisplayPhoto) ...[
                    ProductArt(product: product, height: 164),
                    const SizedBox(height: 12),
                  ],
                  if ((SessionScope.maybeOf(context)?.allergensIn(product) ??
                          const [])
                      .isNotEmpty) ...[
                    Container(
                      key: Key('allergy-chip-${product.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8E1E1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 15,
                            color: Color(0xFFAA3737),
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: LText(
                              'Contains your allergen',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFAA3737),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  LText(
                    product.brand.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: muted,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  LText(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LText(
                    product.variant,
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                  if (product.storeId == StoreId.supermarket)
                    LText(product.size),
                  if (product.equipmentData case final data?)
                    Text(
                      data.sku,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  const SizedBox(height: 8),
                  LText(
                    money(product.priceHalalas),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ).copyWith(color: _accent),
                  ),
                  const SizedBox(height: 6),
                  if (product.isDemoPrice)
                    const LText(
                      'Demo price',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  if (!product.isAvailable) const LText('Unavailable in demo'),
                ],
              ),
            ),
          ),
          if (onSave != null)
            TextButton.icon(
              key: Key('save-${product.id}'),
              onPressed: onSave,
              icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
              label: LText(saved ? 'Saved' : 'Save product'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: FilledButton.tonalIcon(
              key: Key('add-${product.barcode}'),
              onPressed: product.isAvailable ? onAdd : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                backgroundColor: product.storeId == StoreId.equipment
                    ? const Color(0xFFE8EFF6)
                    : const Color(0xFFECF3E8),
                foregroundColor: _accent,
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const LText('Add to cart', style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    ),
  );
}
