import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/retired_products.dart';
import '../models/allergy.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'barcode_scanner.dart';
import 'product_catalog.dart';
import 'local_store.dart';
import 'qr_scan_service.dart';

class ScanFeedback {
  const ScanFeedback(this.message, {required this.success});
  final String message;
  final bool success;
}

/// A product the shopper just added that mentions one of their allergens.
class AllergyAlert {
  const AllergyAlert(this.product, this.allergens);
  final Product product;
  final List<Allergen> allergens;
}

/// Single source of truth for cart quantities and incoming barcode events.
class CartController extends ChangeNotifier {
  CartController({required this.catalog, required this.scanner, this.store}) {
    _restore();
    _restoreSaved();
    _purgeRetiredEquipment();
    _subscription = scanner.barcodes.listen(
      _handleBarcode,
      onError: (Object error) {
        scanFeedback = const ScanFeedback(
          'Scanner unavailable. Please try again.',
          success: false,
        );
        notifyListeners();
      },
    );
  }
  final ProductCatalog catalog;
  StoreId get storeId => catalog.storeId;
  final BarcodeScanner scanner;
  final LocalStore? store;
  final QrScanCooldown cameraCooldown = QrScanCooldown();
  void Function(Order)? onCheckout;
  bool storageFailed = false;
  Future<void> _pendingSave = Future.value();
  Future<void> get saved => _pendingSave;
  String get _storageKey => catalog.storeId == StoreId.supermarket
      ? 'smartcart.cart.v1'
      : 'smartcart.cart.equipment.v3';

  static const _draftIds = {
    'E001': 'E008',
    'E002': 'E009',
    'E003': 'E010',
    'E004': 'E011',
    'E005': 'E012',
    'E006': 'E013',
    'E007': 'E014',
  };

  Iterable<(Object?, bool)> _storedRows({String suffix = ''}) sync* {
    List<Object?> read(String key) {
      try {
        final rows = jsonDecode(store?.read(key) ?? '[]');
        return rows is List ? List<Object?>.of(rows) : const [];
      } catch (_) {
        return const [];
      }
    }

    final key = '$_storageKey$suffix';
    if (storeId == StoreId.supermarket || store?.read(key) != null) {
      for (final row in read(key)) {
        yield (row, false);
      }
      return;
    }
    // v1 contains the original demo identities. v2 was used only by the
    // replacement preview, where the same IDs meant different products.
    for (final row in read('smartcart.cart.equipment.v1$suffix')) {
      yield (row, false);
    }
    for (final row in read('smartcart.cart.equipment.v2$suffix')) {
      yield (row, true);
    }
  }

  // Both of these storage versions used the original public IDs. v2 used
  // its own identities for the researched models and is migrated by _storedRows.
  void _purgeRetiredEquipment() {
    if (store == null || storeId != StoreId.equipment) return;
    for (final version in ['v1', 'v3']) {
      for (final suffix in ['', '.saved']) {
        final key = 'smartcart.cart.equipment.$version$suffix';
        final raw = store!.read(key);
        if (raw == null) continue;
        try {
          final rows = jsonDecode(raw);
          if (rows is! List) continue;
          final remaining = rows
              .where(
                (row) =>
                    !retiredEquipment.containsKey(row is Map ? row['id'] : row),
              )
              .toList();
          if (remaining.length != rows.length) {
            final snapshot = jsonEncode(remaining);
            _pendingSave = _pendingSave
                .then((_) => store!.write(key, snapshot))
                .catchError((Object error) {
                  storageFailed = true;
                });
          }
        } on FormatException {
          // A damaged snapshot must not overwrite a user's recoverable data.
        }
      }
    }
  }

  final Set<String> _savedIds = {};
  List<Product> get savedProducts => List.unmodifiable(
    catalog.products.where((p) => _savedIds.contains(p.id)),
  );
  bool isSaved(Product product) =>
      product.storeId == storeId && _savedIds.contains(product.id);
  void _restoreSaved() {
    for (final (value, draft) in _storedRows(suffix: '.saved')) {
      if (value is! String) continue;
      final id = draft ? _draftIds[value] : value;
      if (id != null && catalog.findById(id) != null) _savedIds.add(id);
    }
  }

  void toggleSaved(Product product) {
    if (product.storeId != storeId || catalog.findById(product.id) == null) {
      throw ArgumentError('Saved products must belong to this store.');
    }
    if (!_savedIds.remove(product.id)) _savedIds.add(product.id);
    notifyListeners();
  }

  void _restore() {
    for (final (row, draft) in _storedRows()) {
      if (row is! Map || row['id'] is! String) continue;
      final savedId = row['id'] as String;
      final id = draft ? _draftIds[savedId] : savedId;
      final product = id == null ? null : catalog.findById(id);
      final quantity = row['quantity'];
      if (product != null &&
          quantity is int &&
          quantity > 0 &&
          quantity <= 9999) {
        _items[product.barcode] = CartItem(
          product: product,
          quantity: quantity,
        );
      }
    }
  }

  @override
  void notifyListeners() {
    if (store != null) {
      final snapshot = jsonEncode(
        items
            .map((item) => {'id': item.product.id, 'quantity': item.quantity})
            .toList(),
      );
      _pendingSave = _pendingSave
          .then((_) => store!.write(_storageKey, snapshot))
          .catchError((Object error) {
            storageFailed = true;
          });
      final savedSnapshot = jsonEncode(_savedIds.toList());
      _pendingSave = _pendingSave
          .then((_) => store!.write('$_storageKey.saved', savedSnapshot))
          .catchError((Object error) {
            storageFailed = true;
          });
    }
    super.notifyListeners();
  }

  Future<bool> scanCamera(String payload, {DateTime? now}) async {
    if (!cameraCooldown.accept(payload, now ?? DateTime.now())) return false;
    // Camera and robot inputs use QR exclusively; legacy codes stay available only
    // through the original manual adapter for backward compatibility with the demo.
    if (catalog.findByQr(payload) == null) {
      scanFeedback = const ScanFeedback(
        'Unknown or invalid QR code. Use a SmartCart product label.',
        success: false,
      );
      notifyListeners();
      return false;
    }
    await scan(payload);
    return true;
  }

  void reportInvalidQr(String payload) {
    final id = catalog.links.idFromUrl(payload) ?? payload.trim();
    scanFeedback = ScanFeedback(
      storeId == StoreId.equipment && retiredEquipment.containsKey(id)
          ? 'This item has been removed from Equipment & Electronics.'
          : payload.trim().isEmpty
          ? 'Enter a product URL or ID.'
          : 'Unknown or invalid QR code. Use a SmartCart product label.',
      success: false,
    );
    notifyListeners();
  }

  final Map<String, CartItem> _items = {};
  late final StreamSubscription<String> _subscription;
  int _orderSequence = 0;
  ScanFeedback? scanFeedback;

  /// Returns the shopper's allergens found in a product. Set by the app.
  List<Allergen> Function(Product)? allergyCheck;
  AllergyAlert? allergyAlert;
  void _checkAllergies(Product product) {
    final found = allergyCheck?.call(product) ?? const <Allergen>[];
    if (found.isNotEmpty) allergyAlert = AllergyAlert(product, found);
  }
  List<CartItem> get items => List.unmodifiable(_items.values);
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  int get totalHalalas =>
      _items.values.fold(0, (sum, item) => sum + item.subtotalHalalas);
  bool get isEmpty => _items.isEmpty;
  int quantityOf(Product product) => _items[product.barcode]?.quantity ?? 0;

  void add(Product product) {
    if (product.storeId != catalog.storeId ||
        catalog.findById(product.id) == null) {
      throw ArgumentError('A cart cannot contain products from another store.');
    }
    _items[product.barcode] = CartItem(
      product: product,
      quantity: quantityOf(product) + 1,
    );
    _checkAllergies(product);
    notifyListeners();
  }

  void decrease(Product product) {
    final quantity = quantityOf(product);
    if (quantity == 0) return;
    if (quantity == 1) {
      _items.remove(product.barcode);
    } else {
      _items[product.barcode] = CartItem(
        product: product,
        quantity: quantity - 1,
      );
    }
    notifyListeners();
  }

  void remove(Product product) {
    if (_items.remove(product.barcode) != null) notifyListeners();
  }

  Future<void> scan(String barcode) async {
    try {
      await scanner.submitBarcode(barcode);
    } catch (_) {
      scanFeedback = const ScanFeedback(
        'Scanner unavailable. Please try again.',
        success: false,
      );
      notifyListeners();
    }
  }

  void _handleBarcode(String barcode) {
    final product = catalog.findByQr(barcode) ?? catalog.findByBarcode(barcode);
    if (product == null) {
      scanFeedback = ScanFeedback(
        barcode.trim().isEmpty
            ? 'Enter a QR payload to scan.'
            : 'Unknown or invalid QR code. Use a SmartCart product label.',
        success: false,
      );
      notifyListeners();
      return;
    }
    _items[product.barcode] = CartItem(
      product: product,
      quantity: quantityOf(product) + 1,
    );
    scanFeedback = ScanFeedback(
      '${product.name} added to cart.',
      success: true,
    );
    _checkAllergies(product);
    notifyListeners();
  }

  Order checkout({DateTime? now}) {
    if (isEmpty) throw StateError('Add a product before checking out.');
    final createdAt = now ?? DateTime.now();
    _orderSequence++;
    final order = Order(
      number: 'SC-${createdAt.microsecondsSinceEpoch}-$_orderSequence',
      createdAt: createdAt,
      items: items,
    );
    _items.clear();
    scanFeedback = null;
    onCheckout?.call(order);
    notifyListeners();
    return order;
  }

  void startNewTrip() {
    _items.clear();
    scanFeedback = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    scanner.dispose();
    super.dispose();
  }
}
