import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../models/product.dart';
import '../widgets/product_photo.dart';
import 'product_detail_screen.dart';

int? productIdFromLink(String link) {
  // Flutter forwards only the path on a warm start.
  final uri = Uri.tryParse(link);
  if (uri == null) return null;
  if (uri.hasScheme) {
    if (uri.scheme != 'chic' || uri.authority != 'store') return null;
  } else if (uri.hasAuthority || !link.startsWith('/')) {
    return null;
  }
  final match = RegExp(r'^/product/([0-9]+)$').firstMatch(uri.path);
  if (match == null) return null;
  final id = int.tryParse(match.group(1) ?? '');
  return id != null && id > 0 ? id : null;
}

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
    final id = productIdFromLink(widget.link);
    if (id == null) return null;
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
