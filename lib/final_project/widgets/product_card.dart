import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import 'product_photo.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final String source;
  const ProductGrid(this.products, this.source, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = (box.maxWidth / (150 * scale.clamp(1, 1.6)))
          .floor()
          .clamp(1, 6);
      final width = (box.maxWidth - 32 - 14 * (columns - 1)) / columns;
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: width * 1.23 + 80 * scale + 12,
          mainAxisSpacing: 12,
          crossAxisSpacing: 14,
        ),
        itemBuilder: (_, i) => ProductCard(
          products[i],
          '$source-${products[i].id}',
          i % 4 == 1 || i % 4 == 2,
        ),
      );
    },
  );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final String tag;
  final bool blush;
  const ProductCard(this.product, this.tag, this.blush, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product, tag)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: tag,
                child: ProductPhoto(product.thumbnail, blush: blush),
              ),
              Positioned(top: 0, right: 0, child: Heart(product)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 10,
          children: [
            Text(
              money(product.price),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            if (product.rating != null)
              Text(
                '★ ${product.rating}',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
