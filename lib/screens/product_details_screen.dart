import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/allergy.dart';
import '../models/product.dart';
import '../services/app_session.dart';
import '../services/cart_controller.dart';
import 'profile_screen.dart';
import '../services/product_links.dart';
import '../widgets/common.dart';
import '../widgets/product_art.dart';
import '../data/legacy_equipment_products.dart' show demoSpecificationNotice;
import '../widgets/product_card.dart';

/// Pops up the red allergy warning once when a product page opens.
class _AllergyAlertOnOpen extends StatefulWidget {
  const _AllergyAlertOnOpen({
    required this.product,
    required this.allergens,
    required this.child,
  });
  final Product product;
  final List<Allergen> allergens;
  final Widget child;
  @override
  State<_AllergyAlertOnOpen> createState() => _AllergyAlertOnOpenState();
}

class _AllergyAlertOnOpenState extends State<_AllergyAlertOnOpen> {
  @override
  void initState() {
    super.initState();
    if (widget.allergens.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showAllergyDialog(context, widget.product, widget.allergens);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.cart,
  });
  final Product product;
  final CartController cart;
  @override
  Widget build(BuildContext context) {
    final grocery = product.groceryData;
    final equipment = product.equipmentData;
    final strings = AppStrings.of(context);
    final allergyHits =
        SessionScope.maybeOf(context)?.allergensIn(product) ?? const [];
    final related = cart.catalog.products
        .where(
          (p) =>
              p.id != product.id &&
              p.category == product.category &&
              p.storeId == product.storeId,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const LText('Product details'),
        actions: [
          IconButton(
            key: const Key('details-store-selector'),
            tooltip: context.tr('Switch store'),
            onPressed: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/', (_) => false),
            icon: const Icon(Icons.apps_rounded),
          ),
          IconButton(
            key: const Key('details-cart'),
            tooltip: context.tr('Cart'),
            onPressed: () =>
                Navigator.of(context)
                    .pushNamed('/${product.storeId.name}/cart'),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: _AllergyAlertOnOpen(
          product: product,
          allergens: allergyHits,
          child: PageBody(
          maxWidth: 1060,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (allergyHits.isNotEmpty) ...[
                AllergyBanner(allergyHits),
                const SizedBox(height: 20),
              ],
              LayoutBuilder(
            builder: (context, box) {
              final artwork = SurfaceCard(
                color: Color(product.backgroundColor),
                child: ProductArt(product: product, height: 300),
              );
              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Eyebrow(
                    '${product.brand} / ${product.category}',
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  LText(
                    product.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  LText(product.variant),
                  const SizedBox(height: 8),
                  LText(product.size),
                  const SizedBox(height: 18),
                  LText(
                    money(product.priceHalalas),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  if (product.isDemoPrice) const LText('Demo price'),
                  const SizedBox(height: 12),
                  LText(
                    product.isAvailable
                        ? 'Demo availability — verify in store'
                        : 'Demo availability — unavailable',
                  ),
                  const SizedBox(height: 18),
                  LText(product.description),
                  const SizedBox(height: 22),
                  ListenableBuilder(
                    listenable: cart,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          key: const Key('details-add'),
                          onPressed: product.isAvailable
                              ? () => cart.add(product)
                              : null,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: LText(
                            cart.quantityOf(product) == 0
                                ? 'Add to cart'
                                : 'Add another · ${cart.quantityOf(product)} in cart',
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          key: const Key('details-save'),
                          onPressed: () => cart.toggleSaved(product),
                          icon: Icon(
                            cart.isSaved(product)
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                          ),
                          label: LText(
                            cart.isSaved(product) ? 'Saved' : 'Save product',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const Key('details-find-in-store'),
                    onPressed: () => Navigator.of(context).pushNamed(
                      '/${product.storeId.name}/map',
                      arguments: product.id,
                    ),
                    icon: const Icon(Icons.location_on_outlined),
                    label: const LText('Find in store'),
                  ),
                  const SizedBox(height: 26),
                  if (grocery != null) ...[
                    _sectionHeading(
                      context,
                      'package',
                      'Allergy and package information',
                    ),
                    const SizedBox(height: 12),
                    SurfaceCard(
                      key: const Key('grocery-allergy-details'),
                      color: const Color(0xFFFFF5E7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const InfoNote(
                            'Always check the physical package label before consuming. Unverified information is not an allergen-free claim.',
                            icon: Icons.warning_amber_rounded,
                          ),
                          const SizedBox(height: 12),
                          _field('Package size', product.size),
                          if (product.packageGtin case final gtin?)
                            _field('Package GTIN', gtin),
                          _field('Allergens', grocery.allergens),
                          _field('Possible traces', grocery.possibleTraces),
                          _field('Ingredients', grocery.ingredients),
                          if (product.countryOfOrigin case final country?)
                            _field('Country of origin', country),
                          _field(
                            'Storage instructions',
                            grocery.storageInstructions,
                          ),
                          _field(
                            'Batch expiry',
                            grocery.batchExpiryDate ??
                                'Check the date printed on the package.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _sectionHeading(context, 'nutrition', 'A look inside'),
                    const SizedBox(height: 8),
                    LText(grocery.nutritionStatus),
                    if (product.nutritionBasis != null)
                      LText(product.nutritionBasis!),
                    const SizedBox(height: 12),
                    if (grocery.nutritionFacts.isNotEmpty)
                      SurfaceCard(
                        key: const Key('grocery-nutrition-details'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final fact in grocery.nutritionFacts.entries)
                              _field(fact.key, fact.value),
                          ],
                        ),
                      ),
                  ],
                  if (equipment != null) ...[
                    _sectionHeading(context, 'specs', 'Specifications'),
                    const SizedBox(height: 12),
                    SurfaceCard(
                      key: const Key('equipment-specifications'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (product.isDemoIdentity) ...[
                            const InfoNote(
                              demoSpecificationNotice,
                              icon: Icons.info_outline,
                            ),
                            const SizedBox(height: 12),
                          ],
                          _field(
                            product.isDemoIdentity ? 'Catalog brand' : 'Brand',
                            product.brand,
                          ),
                          _field(
                            product.isDemoIdentity ? 'Demo design' : 'Model',
                            equipment.model,
                          ),
                          _field(
                            product.isDemoIdentity
                                ? 'Demo reference'
                                : 'Manufacturer part number',
                            equipment.sku,
                          ),
                          if (equipment.dimensions case final dimensions?)
                            _field('Dimensions', dimensions),
                          _field('Materials', equipment.materials),
                          for (final spec in equipment.specifications.entries)
                            _field(spec.key, spec.value),
                          _field('Compatibility', equipment.compatibility),
                          _field(
                            'Included accessories',
                            equipment.includedAccessories,
                          ),
                          _field(
                            product.isDemoIdentity
                                ? 'Demo warranty'
                                : 'Warranty',
                            equipment.warranty,
                          ),
                          _field(
                            product.isDemoIdentity
                                ? 'Manufacturer documentation'
                                : 'Safety instructions',
                            equipment.safetyInstructions,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  LText(
                    'Sources and verification',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${strings.t('Last reviewed')}: ${product.lastReviewed}',
                    textDirection: strings.isArabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                  const SizedBox(height: 8),
                  LText(product.verificationNotes),
                  if (product.unverifiedFields.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const LText(
                      'Details still to confirm',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(product.unverifiedFields.map(strings.t).join(' • ')),
                  ],
                  if (product.imageCredit case final credit?
                      when product.hasDisplayPhoto) ...[
                    const SizedBox(height: 12),
                    LText(
                      product.isGeneratedVisual
                          ? 'AI-generated product visual'
                          : product.isIllustration
                          ? 'Illustration credit'
                          : 'Photo credit',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${credit.author} · ${strings.t(credit.license)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (credit.modified)
                      const LText('Image resized for SmartCart.'),
                    if (product.isGeneratedVisual)
                      const LText('Visual reference'),
                    if (product.imageSourceUrl case final url?)
                      SelectableText(
                        url,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    SelectableText(
                      credit.licenseUrl,
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (product.sources.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LText('No exact product source verified.'),
                    ),
                  for (final source in product.sources)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LText(
                            source.label,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (source.verifiedFields.isNotEmpty)
                            Text(
                              '${strings.t('Verified fields')}: ${source.verifiedFields.map(strings.t).join(', ')}',
                            ),
                          SelectableText(
                            source.url,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  const LText(
                    'Product link',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    cart.catalog.links.urlFor(product.id),
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(height: 8),
                  const LText('Store product link'),
                  SelectableText(
                    cart.catalog.links.storeUrlFor(product.id),
                    textDirection: TextDirection.ltr,
                  ),
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    LText(
                      'Related products',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: related
                          .map(
                            (p) => SizedBox(
                              width: 180,
                              child: ProductCard(
                                product: p,
                                onOpen: () => Navigator.of(context)
                                    .pushNamed(ProductLinks.storePathFor(p.id)),
                                onAdd: () => cart.add(p),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              );
              if (!product.hasDisplayPhoto) {
                return Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: details,
                  ),
                );
              }
              return box.maxWidth >= 760
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: artwork),
                        const SizedBox(width: 36),
                        Expanded(flex: 6, child: details),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [artwork, const SizedBox(height: 26), details],
                    );
            },
          ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String id, String text) =>
      Semantics(
        identifier: 'product-section-$id',
        header: true,
        child: LText(text, style: Theme.of(context).textTheme.titleLarge),
      );

  Widget _field(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LText(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        LText(value),
      ],
    ),
  );
}
