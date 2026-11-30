enum ProductShape { carton, bottle, bar, bag }

enum StoreId { supermarket, equipment }

enum ProductImageUse {
  licensedPhoto,
  localPhoto,
  illustration,
  generatedVisual,
}

const smartCartVisualCredit = ProductImageCredit(
  author: 'SmartCart',
  license: 'Project-generated visual',
  licenseUrl: 'https://openai.com/policies/terms-of-use/',
  use: ProductImageUse.generatedVisual,
);

class ProductImageCredit {
  const ProductImageCredit({
    required this.author,
    required this.license,
    required this.licenseUrl,
    this.modified = false,
    this.use = ProductImageUse.licensedPhoto,
  });

  final String author;
  final String license;
  final String licenseUrl;
  final bool modified;
  final ProductImageUse use;
}

/// A reviewed source. An empty [verifiedFields] means a research lead only;
/// it must not be presented as verification of a product claim.
class ProductSource {
  const ProductSource({
    required this.label,
    required this.url,
    this.verifiedFields = const [],
  });

  final String label;
  final String url;
  final List<String> verifiedFields;
}

class GroceryProductData {
  const GroceryProductData({
    this.expiryDate,
    required this.allergens,
    required this.possibleTraces,
    required this.ingredients,
    required this.storageInstructions,
    this.verifiedFromPackage = false,
    required this.nutritionStatus,
    this.nutritionFacts = const {},
    this.batchExpiryDate,
  });

  final String? expiryDate;
  final String allergens;
  final String possibleTraces;
  final String ingredients;
  final String storageInstructions;
  final bool verifiedFromPackage;
  final String nutritionStatus;
  final Map<String, String> nutritionFacts;

  /// Optional operator entry for a physical package/batch, never inferred from
  /// the catalog review date. Leave null for generic product listings.
  final String? batchExpiryDate;
}

class EquipmentProductData {
  const EquipmentProductData({
    required this.model,
    required this.sku,
    required this.specifications,
    this.dimensions,
    required this.warranty,
    required this.compatibility,
    required this.includedAccessories,
    required this.safetyInstructions,
    this.verifiedFromManufacturer = false,
    required this.materials,
  });

  final String model;
  final String sku;
  final Map<String, String> specifications;
  final String? dimensions;
  final String warranty;
  final String compatibility;
  final String includedAccessories;
  final String safetyInstructions;
  final bool verifiedFromManufacturer;
  final String materials;
}

/// Prices use whole halalas to avoid floating-point rounding errors.
class Product {
  const Product({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.barcode,
    required this.name,
    required this.brand,
    required this.category,
    required this.size,
    required this.priceHalalas,
    this.calories,
    this.protein,
    this.carbohydrates,
    this.fat,
    this.nutritionBasis,
    required this.description,
    required this.shape,
    required this.color,
    required this.backgroundColor,
    required this.artLabel,
    this.imageAsset,
    this.imageFrame,
    this.storeId = StoreId.supermarket,
    this.subcategory,
    this.groceryData,
    this.equipmentData,
    this.isAvailable = true,
    this.variant = 'Not verified',
    this.sources = const [],
    this.lastReviewed = '',
    this.verificationNotes = 'Not verified',
    this.unverifiedFields = const [],
    this.isDemoPrice = true,
    this.isDemoAvailability = true,
    this.isDemoIdentity = false,
    this.imageVerified = false,
    this.imageSourceUrl,
    this.imageAlt,
    this.imageCredit,
    this.countryOfOrigin,
    this.demoReference,
    this.packageGtin,
  });
  final String? packageGtin;
  final String barcode;
  final String id;
  final String nameAr;
  final String descriptionAr;
  // Historical manual scanner adapter, retained for the original integrations.
  // Never encode this value in final labels: use ProductLinks.urlFor(id).
  String get qrPayload => 'SMARTCART:$id';
  final String name;
  final String brand;
  final String category;
  final String? subcategory;
  final String size;
  final int priceHalalas;
  final int? calories;
  final double? protein;
  final double? carbohydrates;
  final double? fat;
  final String? nutritionBasis;
  final String description;
  final ProductShape shape;
  final int color;
  final int backgroundColor;
  final String artLabel;

  final String? imageAsset;

  /// Centered fraction of a square source canvas containing the full product.
  /// Used for archived packshots with large white margins.
  final ({double width, double height})? imageFrame;
  final StoreId storeId;
  final GroceryProductData? groceryData;
  final EquipmentProductData? equipmentData;
  final bool isAvailable;
  final String variant;
  final List<ProductSource> sources;

  /// ISO date when the sources and remaining gaps were reviewed. This is not
  /// a blanket verification date for every field, nor a stock/price timestamp.
  final String lastReviewed;
  final String verificationNotes;
  final List<String> unverifiedFields;
  final bool isDemoPrice;
  final bool isDemoAvailability;
  final bool isDemoIdentity;
  final bool imageVerified;
  final String? imageSourceUrl;
  final String? imageAlt;
  final ProductImageCredit? imageCredit;
  final String? countryOfOrigin;
  final String? demoReference;

  bool get isIllustration => imageCredit?.use == ProductImageUse.illustration;
  bool get isGeneratedVisual =>
      imageCredit?.use == ProductImageUse.generatedVisual;
  bool get hasDisplayPhoto =>
      imageAsset != null &&
      (imageVerified || isIllustration || isGeneratedVisual);
  bool get canPublishImage =>
      hasDisplayPhoto &&
      imageCredit != null &&
      imageCredit!.use != ProductImageUse.localPhoto;
}

String money(int halalas) => 'SAR ${(halalas / 100).toStringAsFixed(2)}';
