import '../l10n/app_strings.dart';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/cart_controller.dart';
import '../services/product_links.dart';
import '../widgets/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    required this.cart,
    this.savedOnly = false,
    this.initialCategory,
  });
  final CartController cart;
  final bool savedOnly;
  final String? initialCategory;
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late String category = widget.initialCategory ?? 'All';
  String subcategory = 'All subcategories';
  String query = '';
  String brand = 'All brands';
  String sort = 'Featured';
  bool availableOnly = false;
  RangeValues? priceRange;

  @override
  void didUpdateWidget(covariant ProductsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cart.catalog.storeId != widget.cart.catalog.storeId) {
      category = 'All';
      subcategory = 'All subcategories';
      query = '';
      brand = 'All brands';
      sort = 'Featured';
      availableOnly = false;
      priceRange = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = widget.cart.catalog;
    final accent = catalog.storeId == StoreId.equipment
        ? const Color(0xFF244C72)
        : forest;
    final categories = catalog.products.map((p) => p.category).toSet().toList()
      ..sort();
    final subcategories =
        catalog.products
            .where(
              (product) => category == 'All' || product.category == category,
            )
            .map((product) => product.subcategory)
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final brands = catalog.products.map((p) => p.brand).toSet().toList()
      ..sort();
    final maximumPrice =
        catalog.products.fold<int>(
          0,
          (maximum, product) =>
              product.priceHalalas > maximum ? product.priceHalalas : maximum,
        ) /
        100;
    final priceCeiling = maximumPrice > 0 ? maximumPrice : 1.0;
    final currentPriceRange = priceRange ?? RangeValues(0, priceCeiling);
    final products = catalog.products.where((product) {
      final grocery = product.groceryData;
      final equipment = product.equipmentData;
      final searchable = [
        product.name,
        product.nameAr,
        product.brand,
        product.category,
        product.subcategory ?? '',
        product.variant,
        equipment?.model ?? '',
        equipment?.sku ?? '',
        context.tr(product.category),
        if (product.subcategory != null) context.tr(product.subcategory!),
        grocery?.allergens ?? '',
        grocery?.possibleTraces ?? '',
        grocery?.ingredients ?? '',
        ...?equipment?.specifications.values,
      ].join(' ').toLowerCase();
      return (!widget.savedOnly || widget.cart.isSaved(product)) &&
          (category == 'All' || product.category == category) &&
          (subcategory == 'All subcategories' ||
              product.subcategory == subcategory) &&
          (brand == 'All brands' || product.brand == brand) &&
          (!availableOnly || product.isAvailable) &&
          product.priceHalalas / 100 >= currentPriceRange.start &&
          product.priceHalalas / 100 <= currentPriceRange.end &&
          searchable.contains(query.trim().toLowerCase());
    }).toList();
    if (sort == 'Price: low to high') {
      products.sort((a, b) => a.priceHalalas.compareTo(b.priceHalalas));
    } else if (sort == 'Price: high to low') {
      products.sort((a, b) => b.priceHalalas.compareTo(a.priceHalalas));
    } else if (sort == 'Name') {
      products.sort((a, b) => a.name.compareTo(b.name));
    }
    final equipment = catalog.storeId == StoreId.equipment;
    final categoryOptions = ['All', ...categories];
    void selectCategory(String value) => setState(() {
      category = value;
      subcategory = 'All subcategories';
    });

    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeading(
            eyebrow: equipment
                ? 'Tools and useful technology'
                : 'The everyday collection',
            title: widget.savedOnly
                ? 'Saved products'
                : equipment
                ? 'Equipment for everyday projects'
                : 'Fresh picks for your cart',
            subtitle: equipment
                ? 'Explore tools, home equipment and electronics.'
                : 'A few familiar favourites. A smarter way to shop.',
          ),
          TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: context.tr(
                equipment ? 'Search equipment' : 'Search your essentials',
              ),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 18),
          if (equipment && MediaQuery.sizeOf(context).width < 600)
            DropdownButtonFormField<String>(
              key: const Key('compact-category-filter'),
              initialValue: category,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.tr('Category')),
              items: [
                for (final value in categoryOptions)
                  DropdownMenuItem(
                    value: value,
                    child: LText(value == 'All' ? 'All products' : value),
                  ),
              ],
              onChanged: (value) {
                if (value != null) selectCategory(value);
              },
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categoryOptions
                  .map(
                    (value) => ChoiceChip(
                      label: LText(value == 'All' ? 'All products' : value),
                      selected: category == value,
                      onSelected: (_) => selectCategory(value),
                      showCheckmark: false,
                      selectedColor: accent,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: category == value ? Colors.white : muted,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: category == value ? accent : border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  )
                  .toList(),
            ),
          if (category != 'All' && subcategories.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['All subcategories', ...subcategories]
                  .map(
                    (value) => ChoiceChip(
                      label: LText(value),
                      selected: subcategory == value,
                      onSelected: (_) => setState(() => subcategory = value),
                      selectedColor: accent.withValues(alpha: 0.14),
                      showCheckmark: false,
                      side: BorderSide(color: accent.withValues(alpha: 0.35)),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 14),
          ExpansionTile(
            key: const Key('catalog-filters'),
            title: const LText('Filters and sorting'),
            leading: const Icon(Icons.tune_rounded),
            maintainState: true,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: border),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: border),
            ),
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,
            childrenPadding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      key: const Key('brand-filter'),
                      isExpanded: true,
                      initialValue: brand,
                      decoration: InputDecoration(
                        labelText: context.tr('Brand'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'All brands',
                          child: LText('All brands'),
                        ),
                        ...brands.map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: LText(value),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => brand = value ?? 'All brands'),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      key: const Key('sort-products'),
                      isExpanded: true,
                      initialValue: sort,
                      decoration: InputDecoration(
                        labelText: context.tr('Sort by'),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Featured',
                          child: LText('Featured'),
                        ),
                        DropdownMenuItem(
                          value: 'Price: low to high',
                          child: LText('Price: low to high'),
                        ),
                        DropdownMenuItem(
                          value: 'Price: high to low',
                          child: LText('Price: high to low'),
                        ),
                        DropdownMenuItem(value: 'Name', child: LText('Name')),
                      ],
                      onChanged: (value) =>
                          setState(() => sort = value ?? 'Featured'),
                    ),
                  ),
                  if (catalog.products.any((product) => !product.isAvailable))
                    FilterChip(
                      key: const Key('available-filter'),
                      label: const LText('Demo availability: available'),
                      selected: availableOnly,
                      onSelected: (value) =>
                          setState(() => availableOnly = value),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                key: const Key('price-filter'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: LText(
                            'Demo price range',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          'SAR ${currentPriceRange.start.toStringAsFixed(0)}–${currentPriceRange.end.toStringAsFixed(0)}',
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: currentPriceRange,
                      min: 0,
                      max: priceCeiling,
                      divisions: priceCeiling.ceil().clamp(1, 200).toInt(),
                      activeColor: accent,
                      labels: RangeLabels(
                        currentPriceRange.start.toStringAsFixed(0),
                        currentPriceRange.end.toStringAsFixed(0),
                      ),
                      onChanged: (value) => setState(() => priceRange = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LText(
            '${products.length} ${equipment ? 'equipment items' : 'essentials to explore'}',
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (products.isEmpty)
            const SurfaceCard(
              child: InfoNote(
                'No products found. Try another name or category.',
                icon: Icons.search_off_rounded,
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? (equipment ? 4 : 5)
                  : constraints.maxWidth >= 700
                  ? 3
                  : constraints.maxWidth >= 310
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - (columns - 1) * 14) / columns;
              return Wrap(
                spacing: 14,
                runSpacing: 18,
                children: products
                    .map(
                      (product) => SizedBox(
                        width: width,
                        child: ProductCard(
                          product: product,
                          onOpen: () => Navigator.of(context)
                              .pushNamed(ProductLinks.storePathFor(product.id)),
                          saved: widget.cart.isSaved(product),
                          onSave: () => widget.cart.toggleSaved(product),
                          onAdd: () {
                            widget.cart.add(product);
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: LText(
                                  '${product.name} added to cart.',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 28),
          InfoNote(
            equipment
                ? 'Demo prices and checkout. See product sources for seller and warranty information.'
                : 'Demo price and demo availability. Check the physical package for current product information.',
          ),
        ],
      ),
    );
  }
}
