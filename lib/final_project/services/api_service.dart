import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  Future<List<Product>>? _loading;
  Future<List<Product>> fetchProducts() {
    return _loading ??= _download().whenComplete(() => _loading = null);
  }

  Future<List<Product>> _download() async {
    try {
      final uri = Uri.https('dummyjson.com', '/products', {
        'limit': '0',
        'select': 'id,title,category,price,images,thumbnail,description,rating',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw const FormatException();
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final products = (data['products'] as List)
          .where((item) => categories.containsKey(item['category']))
          .map((item) => Product.fromJson(item))
          .toList();
      products.sort(
        (a, b) => categories.keys
            .toList()
            .indexOf(a.category)
            .compareTo(categories.keys.toList().indexOf(b.category)),
      );
      if (products.isEmpty) throw const FormatException();
      return products;
    } on TimeoutException {
      throw 'The store took too long to respond.';
    } on http.ClientException {
      throw 'Check your internet connection.';
    } catch (_) {
      throw 'The collection is unavailable right now.';
    }
  }
}
