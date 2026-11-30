import '../models/product.dart';

const _originalCatalog = ProductSource(
  label: 'Original SmartCart equipment listing',
  url: 'https://smartcart-grad-2026-9f27.web.app/equipment/products',
  verifiedFields: ['Original catalog identity'],
);

const _illustrationCredit = ProductImageCredit(
  author: 'SmartCart',
  license: 'Project-generated illustration',
  licenseUrl: 'https://openai.com/policies/terms-of-use/',
  use: ProductImageUse.illustration,
);
const _demoWarranty =
    '12 months of example coverage in the student checkout scenario.';
const _physicalManual =
    'Refer to the manufacturer’s manual and rating label supplied with the physical item.';
const demoSpecificationNotice =
    'Demo information — not a manufacturer specification or actual warranty.';

/// The two retained demonstration records from the original hosted catalog.
/// The internal codes identify demonstration entries, not manufacturer models.
const legacyEquipmentProducts = <Product>[
  Product(
    id: 'E001',
    barcode: 'SC-E001',
    name: 'Cordless Drill Driver',
    nameAr: 'مثقاب كهربائي متعدد الاستخدامات',
    description: 'A cordless drill design with a textured grip and a compact base, illustrated for the SmartCart workshop.',
    descriptionAr:
        'تصميم لمثقاب لاسلكي بمقبض محبب وقاعدة مدمجة، مرسوم لورشة سمارت كارت.',
    brand: 'SmartCart Demo',
    category: 'Tools & workshop',
    subcategory: 'Power tools',
    size: 'Tool',
    priceHalalas: 24900,
    storeId: StoreId.equipment,
    shape: ProductShape.bag,
    color: 0xFF244C72,
    backgroundColor: 0xFFF0F3F7,
    artLabel: '',

    isDemoIdentity: true,
    variant: 'Slate blue · cordless drill concept',
    imageAsset: 'assets/products/demo-drill-illustration.png',
    imageAlt: 'Slate-blue cordless drill illustration with a graphite grip and compact base',
    imageCredit: _illustrationCredit,
    demoReference: 'SC-TOOL-001',
    lastReviewed: '2026-11-28',
    verificationNotes: 'The original catalog supplied the drill name and reference. SmartCart created the illustration and example specifications for this design.',
    equipmentData: EquipmentProductData(
      model: 'Cordless drill concept',
      sku: 'SC-TOOL-001',
      materials: 'Illustrated plastic housing and textured grip.',
      dimensions: '19 × 7 × 21 cm (illustrative)',
      specifications: {
        'Grip style': 'Pistol grip',
        'Finish': 'Slate blue and graphite',
      },
      compatibility: 'The original entry identifies no battery platform or compatible accessories.',
      includedAccessories: 'Illustrated drill body and compact base.',
      warranty: _demoWarranty,
      safetyInstructions: _physicalManual,
    ),
    sources: [_originalCatalog],
  ),
  Product(
    id: 'E006',
    barcode: 'SC-E006',
    name: 'USB-C Wall Charger',
    nameAr: 'شاحن USB-C',
    description: 'A compact single-port charger design for the SmartCart desk accessories collection.',
    descriptionAr: 'تصميم لشاحن جداري مدمج بمنفذ واحد ضمن مجموعة ملحقات المكتب في سمارت كارت.',
    brand: 'SmartCart Demo',
    category: 'Accessories & spare parts',
    subcategory: 'Chargers',
    size: '1 piece',
    priceHalalas: 6900,
    storeId: StoreId.equipment,
    shape: ProductShape.bag,
    color: 0xFF244C72,
    backgroundColor: 0xFFF0F3F7,
    artLabel: '',

    isDemoIdentity: true,
    variant: 'Slate blue · single-port charger concept',
    imageAsset: 'assets/products/demo-charger-illustration.png',
    imageAlt:
        'Slate-blue wall charger illustration showing a single USB-C port',
    imageCredit: _illustrationCredit,
    demoReference: 'SC-ACC-006',
    lastReviewed: '2026-11-28',
    verificationNotes: 'The original catalog supplied the charger name and reference. SmartCart created the illustration and example specifications for this design.',
    equipmentData: EquipmentProductData(
      model: 'Single-port wall charger concept',
      sku: 'SC-ACC-006',
      materials: 'Illustrated matte plastic shell.',
      dimensions: '5 × 4 × 3 cm (illustrative housing)',
      specifications: {
        'Port shown': 'One USB-C receptacle',
        'Finish': 'Slate blue and graphite',
      },
      compatibility: 'The concept shows a USB-C port. Device support and charging protocols require the physical model number.',
      includedAccessories:
          'Charger body only. A cable is outside this demo kit.',
      warranty: _demoWarranty,
      safetyInstructions: _physicalManual,
    ),
    sources: [_originalCatalog],
  ),
];
