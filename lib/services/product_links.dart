/// Canonical product links shared by the website, external labels and robot.
/// No placeholder public URL is generated: deployment supplies PUBLIC_SITE_URL.
class ProductLinks {
  ProductLinks(this.origin, {bool allowLocalHttp = false}) {
    final local = ['localhost', '127.0.0.1'].contains(origin.host);
    if ((!origin.isScheme('https') &&
            !(allowLocalHttp && local && origin.isScheme('http'))) ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty ||
        origin.hasQuery ||
        origin.hasFragment ||
        (origin.path.isNotEmpty && origin.path != '/')) {
      throw ArgumentError('A canonical HTTPS site origin is required.');
    }
  }
  final Uri origin;

  factory ProductLinks.forApplication() {
    const configured = String.fromEnvironment('PUBLIC_SITE_URL');
    if (configured.isNotEmpty) return ProductLinks(Uri.parse(configured));
    // Local preview only. Production will be built with its actual HTTPS origin.
    final base = Uri.base;
    if (base.isScheme('https')) return ProductLinks(Uri.parse(base.origin));
    return ProductLinks(
      Uri.parse('http://localhost:8080'),
      allowLocalHttp: true,
    );
  }

  String urlFor(String id) {
    if (!RegExp(r'^[PE]\d{3}$').hasMatch(id)) {
      throw ArgumentError('Invalid product ID.');
    }
    return origin.resolve('/product/$id').toString();
  }

  String? idFromUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.scheme != origin.scheme ||
        uri.host != origin.host ||
        uri.port != origin.port ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    return idFromPath(uri.path);
  }

  static String storePathFor(String id) {
    if (!RegExp(r'^[PE]\d{3}$').hasMatch(id)) {
      throw ArgumentError('Invalid product ID.');
    }
    return '/${id.startsWith('P') ? 'supermarket' : 'equipment'}/product/$id';
  }

  String storeUrlFor(String id) => origin.resolve(storePathFor(id)).toString();

  static String? idFromPath(String path) {
    final legacy = RegExp(r'^/product/([PE]\d{3})$').firstMatch(path);
    if (legacy != null) return legacy.group(1);
    final scoped = RegExp(r'^/(supermarket|equipment)/product/([PE]\d{3})$')
        .firstMatch(path);
    if (scoped == null) return null;
    final id = scoped.group(2)!;
    return (scoped.group(1) == 'supermarket') == id.startsWith('P') ? id : null;
  }
}
