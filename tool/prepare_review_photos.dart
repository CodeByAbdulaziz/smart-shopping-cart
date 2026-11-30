import 'dart:convert';
import 'dart:io';

/// Optional historical comparison images, separate from the Flutter asset list.
/// The grocery reference files are preserved at archive revision 4f53d52.
Future<void> main() async {
  const sources = [
    (
      '0301200.jpg',
      'https://www.knipex.com/sites/default/files/Product%20data%20sheet%20EN%2003%2001%20200.pdf',
      2,
      '8ec70ecf55828cf302c8aa2a583693859c329661',
    ),
    (
      'twin-8.jpg',
      'https://www.knipex.com/sites/default/files/Product%20data%20sheet%20EN%2073%2071%20180.pdf',
      8,
      'e5911e36709e9ec8a6f7b255ffd2d40d64414567',
    ),
    (
      'm185.png',
      'https://resource.logitech.com/content/dam/logitech/en/products/mice/m185/gallery/m185-gallery-1-grey-emea.png',
      0,
      '4209b2e8f582b9a80a71cfd41106d69cb0c49f22',
    ),
  ];
  final dir = await Directory('assets/review').create(recursive: true);
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    for (final (name, url, imageNumber, digest) in sources) {
      final file = File('${dir.path}/$name');
      if (await file.exists() && await _digest(file) == digest) continue;
      final response = await (await client.getUrl(Uri.parse(url))).close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }
      final bytes = await response.fold(
        <int>[],
        (data, chunk) => data..addAll(chunk),
      );
      final jpegOrPng = imageNumber == 0
          ? bytes
          : _sheetPhoto(bytes, imageNumber);
      final staging = await dir.createTemp('source-');
      final candidate = await File('${staging.path}/$name')
          .writeAsBytes(jpegOrPng);
      try {
        if (await _digest(candidate) != digest) {
          throw StateError(
            'The publisher image for $name changed. Inspect the new variant and permissions.',
          );
        }
        await candidate.copy(file.path);
      } finally {
        await candidate.delete();
        await staging.delete();
      }
    }
  } finally {
    client.close(force: true);
  }
}

Future<String> _digest(File file) async {
  final result = await Process.run('git', [
    'hash-object',
    '--no-filters',
    file.absolute.path,
  ]);
  if (result.exitCode != 0) throw StateError(result.stderr.toString());
  return result.stdout.toString().trim();
}

// The two versioned manufacturer sheets store their product JPEG inside a
// zlib-compressed PDF image stream. The digest protects against a sheet revision.
List<int> _sheetPhoto(List<int> bytes, int number) {
  final pdf = latin1.decode(bytes);
  final stream = RegExp(
    '/Name /Im$number'
    r'\s*/Type /XObject\s*/Length (\d+) 0 R\s*/Filter \[/FlateDecode /DCTDecode\][^>]+>>\s*stream\r?\n',
  ).firstMatch(pdf);
  if (stream == null) {
    throw FormatException('Image $number missing from product sheet');
  }
  final size = RegExp(
    '\n${stream[1]} 0 obj'
    r'\s+(\d+)',
  ).firstMatch(pdf);
  if (size == null) throw const FormatException('Missing PDF image length');
  return zlib.decode(
    bytes.sublist(stream.end, stream.end + int.parse(size[1]!)),
  );
}
