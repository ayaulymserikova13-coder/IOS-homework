import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../models/product.dart';
import '../widgets/product_photo.dart';
import 'product_detail_screen.dart';

class LinkScreen extends StatefulWidget {
  final String link;
  final ApiService api;
  const LinkScreen(this.link, this.api, {super.key});
  @override
  State<LinkScreen> createState() => _LinkState();
}

class _LinkState extends State<LinkScreen> {
  late Future<Product?> product = find();
  Future<Product?> find() async {
    final uri = Uri.tryParse(widget.link);
    // Flutter forwards only the path when the app is already running.
    if (uri == null ||
        (uri.hasScheme && (uri.scheme != 'chic' || uri.host != 'store')) ||
        uri.pathSegments.length != 2 ||
        uri.pathSegments.first != 'product') {
      return null;
    }
    final id = int.tryParse(uri.pathSegments.last);
    if (id == null || id < 1) return null;
    final products = await widget.api.fetchProducts();
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Product?>(
    future: product,
    builder: (context, result) {
      final found = result.data;
      if (found != null) {
        return ProductDetailScreen(found, 'link-${found.id}');
      }
      return Scaffold(
        appBar: AppBar(title: const Text('CHIC')),
        body: result.hasError
            ? StoreMessage(
                'Could not load product',
                'Retry',
                () => setState(() => product = find()),
                Icons.cloud_off,
              )
            : result.connectionState == ConnectionState.done
            ? StoreMessage(
                'Product not found',
                'Back to store',
                () => Navigator.popUntil(context, (r) => r.isFirst),
                Icons.search_off,
              )
            : const Center(child: CircularProgressIndicator()),
      );
    },
  );
}
