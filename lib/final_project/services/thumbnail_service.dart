import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

// Keep the original pixels of the product and remove only transparent margins.
Uint8List trimThumbnail(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null || !image.hasAlpha) return bytes;
  final trimmed = img.trim(image, mode: img.TrimMode.transparent, padding: 4);
  return img.encodePng(trimmed, level: 1);
}

class ThumbnailService {
  static final _cache = <String, Future<Uint8List>>{};
  static Future<Uint8List> load(String url) {
    if (_cache.length >= 48 && !_cache.containsKey(url)) {
      _cache.remove(_cache.keys.first);
    }
    return _cache.putIfAbsent(url, () => _fetch(url));
  }

  static Future<Uint8List> _fetch(String url) async {
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) throw const FormatException();
      return await compute(trimThumbnail, response.bodyBytes);
    } catch (_) {
      _cache.remove(url);
      rethrow;
    }
  }
}
