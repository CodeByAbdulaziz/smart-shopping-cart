import '../models/product.dart';
import 'product_links.dart';

class ProductCatalog {
  ProductCatalog(List<Product> products, {ProductLinks? links})
    : products = List.unmodifiable(products),
      storeId = products.isEmpty ? StoreId.supermarket : products.first.storeId,
      links = links ?? ProductLinks.forApplication() {
    if (products.any((product) => product.storeId != storeId)) {
      throw ArgumentError('A product catalog cannot mix store identities.');
    }
  }
  final List<Product> products;
  final StoreId storeId;
  final ProductLinks links;
  Product? findByPublicQr(String payload) {
    final id = links.idFromUrl(payload);
    return id == null ? null : findById(id);
  }

  Product? findById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Product? findByQr(String payload) {
    // Original internal-code adapter retained for the existing regression tests.
    // Public URL scans use findByPublicQr and never auto-add through this adapter.
    final value = payload.trim();
    final publicProduct = findByPublicQr(value);
    if (publicProduct != null) return publicProduct;
    final match = RegExp(r'^SMARTCART:([PE]\d{3})$').firstMatch(value);
    return match == null ? null : findById(match.group(1)!);
  }

  Product? findByBarcode(String barcode) {
    final normalized = barcode.trim();
    for (final product in products) {
      if (product.barcode == normalized) return product;
    }
    return null;
  }
}
