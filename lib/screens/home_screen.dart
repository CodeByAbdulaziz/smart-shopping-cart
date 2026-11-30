import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/product.dart';
import '../services/cart_controller.dart';
import '../services/product_links.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/product_art.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.cart,
    required this.onShop,
    required this.onScan,
    required this.onMap,
  });
  final CartController cart;
  final VoidCallback onShop, onScan, onMap;
  @override
  Widget build(BuildContext context) {
    final equipment = cart.storeId == StoreId.equipment;
    final accent = Theme.of(context).colorScheme.primary;
    final products = cart.catalog.products;
    final categories = products.map((product) => product.category).toSet();
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(
              MediaQuery.sizeOf(context).width < 600 ? 24 : 44,
            ),
            decoration: BoxDecoration(
              color: equipment
                  ? const Color(0xFF132B46)
                  : const Color(0xFFE3EFDC),
              borderRadius: BorderRadius.circular(equipment ? 12 : 32),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final introduction = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(
                      equipment
                          ? 'TOOLS / TECHNOLOGY / HOME'
                          : 'A LITTLE SMARTER. A LOT EASIER.',
                      color: equipment ? const Color(0xFFADCFF0) : accent,
                    ),
                    const SizedBox(height: 22),
                    if (equipment) ...[
                      const Icon(
                        Icons.handyman_outlined,
                        size: 56,
                        color: Color(0xFFF4B76D),
                      ),
                      const SizedBox(height: 18),
                    ],
                    LText(
                      equipment
                          ? 'Make room for\nyour next project.'
                          : 'Your everyday shop,\nreimagined.',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: equipment ? Colors.white : accent,
                            height: 1.15,
                          ),
                    ),
                    const SizedBox(height: 16),
                    LText(
                      equipment
                          ? 'Useful tools. Thoughtful technology. A place for every project.'
                          : 'Pick your favourites. Scan as you go.\nEnjoy a simpler way to fill your cart.',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: equipment
                            ? const Color(0xFFD5E1EF)
                            : const Color(0xFF405D48),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton(
                          key: const Key('start-shopping'),
                          onPressed: onShop,
                          style: FilledButton.styleFrom(
                            backgroundColor: equipment
                                ? const Color(0xFFF4B76D)
                                : accent,
                            foregroundColor: equipment
                                ? const Color(0xFF132B46)
                                : Colors.white,
                          ),
                          child: const LText('Explore products'),
                        ),
                        OutlinedButton(
                          onPressed: onMap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: equipment ? Colors.white : accent,
                          ),
                          child: const LText('Store map'),
                        ),
                      ],
                    ),
                  ],
                );
                if (!equipment) {
                  final heroProducts = [
                    'P001',
                    'P002',
                    'P003',
                  ].map(cart.catalog.findById).nonNulls.toList();
                  final gallery = _GroceryHeroPhotos(products: heroProducts);
                  return box.maxWidth >= 720
                      ? Row(
                          children: [
                            Expanded(child: introduction),
                            const SizedBox(width: 28),
                            Expanded(child: gallery),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            introduction,
                            const SizedBox(height: 24),
                            gallery,
                          ],
                        );
                }
                if (box.maxWidth < 720 || products.isEmpty) {
                  return introduction;
                }
                final featured = products
                    .where((p) => p.hasDisplayPhoto)
                    .firstOrNull;
                if (featured == null) return introduction;
                return Row(
                  children: [
                    Expanded(flex: 3, child: introduction),
                    const SizedBox(width: 28),
                    Expanded(
                      flex: 2,
                      child: Material(
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        color: const Color(0xFFF8FAFC),
                        child: InkWell(
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed(ProductLinks.storePathFor(featured.id)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ProductArt(product: featured, height: 185),
                                const SizedBox(height: 10),
                                LText(
                                  featured.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 28),
          LText(
            'Shop by department',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ActionChip(
                avatar: const Icon(Icons.qr_code_scanner, size: 18),
                label: const LText('Try the scanner'),
                onPressed: onScan,
              ),
              for (final category in categories)
                ActionChip(
                  label: LText(category),
                  onPressed: () => Navigator.of(context).pushNamed(
                    '/${cart.storeId.name}/products',
                    arguments: category,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          LText(
            equipment ? 'Equipment catalog' : 'Grocery catalog',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 850
                  ? 4
                  : box.maxWidth >= 450
                  ? 2
                  : 1;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: products
                    .map(
                      (product) => SizedBox(
                        width: (box.maxWidth - (columns - 1) * 16) / columns,
                        child: ProductCard(
                          product: product,
                          onOpen: () => Navigator.of(context)
                              .pushNamed(ProductLinks.storePathFor(product.id)),
                          onAdd: () => cart.add(product),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          const InfoNote(
            'Demo price and demo availability. No live pricing or inventory.',
          ),
        ],
      ),
    );
  }
}

class _GroceryHeroPhotos extends StatelessWidget {
  const _GroceryHeroPhotos({required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = (box.maxWidth * .39).clamp(88.0, 195.0).toDouble();
      return Row(
        key: const Key('grocery-hero-gallery'),
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final product in products) ...[
            if (product != products.first) const SizedBox(width: 5),
            Expanded(
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key('hero-${product.id}'),
                  onTap: () =>
                      Navigator.of(context)
                          .pushNamed(ProductLinks.storePathFor(product.id)),
                  child: ProductArt(
                    product: product,
                    height: height * (product.id == 'P002' ? 1 : .84),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}
