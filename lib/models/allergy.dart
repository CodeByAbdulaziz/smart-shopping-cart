import 'product.dart';

/// Common food allergens a shopper can add to their profile.
///
/// Matching is a keyword check over the product's allergen, trace and
/// ingredient text. It is a helpful reminder only: shoppers must still read
/// the physical package.
enum Allergen {
  milk('Milk & dairy', r'milk|dairy|lactose|cheese|butter|buttermilk|cream|whey'),
  gluten('Wheat & gluten', r'wheat|gluten|barley|rye|oats?'),
  eggs('Eggs', r'eggs?'),
  peanuts('Peanuts', r'peanuts?|groundnuts?'),
  treeNuts(
    'Tree nuts',
    r'nuts?|almonds?|hazelnuts?|cashews?|pistachios?|walnuts?|pecans?',
  ),
  soy('Soy', r'soy|soya|soybeans?'),
  sesame('Sesame', r'sesame|tahini'),
  fish('Fish', r'fish|tuna|salmon|anchov(?:y|ies)|sardines?'),
  shellfish(
    'Shellfish',
    r'shellfish|crustaceans?|shrimps?|prawns?|crabs?|lobsters?',
  );

  const Allergen(this.label, this._pattern);

  /// English label. It is also the translation key for Arabic.
  final String label;
  final String _pattern;

  RegExp get _regex => RegExp('\\b(?:$_pattern)\\b', caseSensitive: false);

  static Allergen? byName(String name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Allergens from [profile] that the product's label text mentions.
List<Allergen> allergensInProduct(Product product, Iterable<Allergen> profile) {
  final data = product.groceryData;
  if (data == null) return const [];
  final text = '${data.allergens}\n${data.possibleTraces}\n${data.ingredients}';
  return [
    for (final allergen in Allergen.values)
      if (profile.contains(allergen) && allergen._regex.hasMatch(text))
        allergen,
  ];
}

/// Supermarket chains the shopper can choose from.
enum SupermarketChain {
  tamimi('Tamimi Markets', 0xFFC8102E),
  othaim('Othaim Markets', 0xFF00843D),
  panda('Panda', 0xFFE87722);

  const SupermarketChain(this.label, this.color);

  /// English label. It is also the translation key for Arabic.
  final String label;
  final int color;

  static SupermarketChain? byName(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
