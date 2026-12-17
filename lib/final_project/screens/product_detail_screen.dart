import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/product_photo.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String tag;
  const ProductDetailScreen(this.product, this.tag, {super.key});
  @override
  State<ProductDetailScreen> createState() => _DetailState();
}

class _DetailState extends State<ProductDetailScreen> {
  int page = 0;
  String? size;
  void add() {
    final p = widget.product;
    final valid = size != null || p.sizes.isEmpty;
    if (valid) context.read<CartProvider>().addItem(p, size);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            valid ? 'Added to your cart' : 'Please select a size first.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final photos = p.images.isEmpty ? [p.thumbnail] : p.images;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(categories[p.category] ?? 'CHIC'),
        actions: [Heart(p)],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: add,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Add to Cart'),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            SizedBox(
              height: (MediaQuery.sizeOf(context).height * .42).clamp(
                220.0,
                510.0,
              ),
              child: PageView.builder(
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (_, i) {
                  final photo = ProductPhoto(photos[i]);
                  return i == 0 ? Hero(tag: widget.tag, child: photo) : photo;
                },
              ),
            ),
            if (photos.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    for (int i = 0; i < photos.length; i++)
                      Container(
                        height: 6,
                        width: page == i ? 20 : 6,
                        decoration: BoxDecoration(
                          color: page == i
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            Text(p.title, style: headline),
            const SizedBox(height: 8),
            Wrap(
              spacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  money(p.price),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (p.rating != null) Text('★  ${p.rating}'),
              ],
            ),
            if (p.sizes.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text('Select size  ·  Demo sizes'),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in p.sizes)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(s),
                      selected: s == size,
                      onSelected: (_) => setState(() => size = s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text(
              p.description,
              style: TextStyle(height: 1.6, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
