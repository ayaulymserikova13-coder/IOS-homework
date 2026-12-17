import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import 'product_photo.dart';

class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final String source;
  const ProductGrid(this.products, this.source, {super.key});
  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = (box.crossAxisExtent / (150 * scale.clamp(1, 1.6)))
          .floor()
          .clamp(1, 6);
      final width = (box.crossAxisExtent - 28 - 8 * (columns - 1)) / columns;
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
        sliver: SliverGrid.builder(
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: width * 1.15 + 60 * scale + 10,
            mainAxisSpacing: 10,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (_, i) =>
              ProductCard(products[i], '$source-${products[i].id}'),
        ),
      );
    },
  );
}

class ProductCard extends StatelessWidget {
  final Product product;
  final String tag;
  const ProductCard(this.product, this.tag, {super.key});
  @override
  Widget build(BuildContext context) => InkWell(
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
                child: ProductPhoto(product.thumbnail, thumbnail: true),
              ),
              Positioned(top: 0, right: 0, child: Heart(product)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, height: 1.22),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Expanded(
              child: Text(
                money(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (product.rating != null &&
                MediaQuery.textScalerOf(context).scale(14) <= 15)
              Text(
                '★ ${product.rating}',
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
