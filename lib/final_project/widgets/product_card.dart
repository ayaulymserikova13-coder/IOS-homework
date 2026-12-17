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
      final scaler = MediaQuery.textScalerOf(context);
      final columns =
          (box.crossAxisExtent / (158 * (scaler.scale(15) / 15).clamp(1, 2)))
              .floor()
              .clamp(1, 5);
      final width = (box.crossAxisExtent - 32 - 12 * (columns - 1)) / columns;
      final textHeight =
          2 * scaler.scale(15) * 1.25 + scaler.scale(17) * 1.25 + 18;
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: width * 1.25 + textHeight,
            mainAxisSpacing: 21,
            crossAxisSpacing: 12,
          ),
          itemCount: products.length,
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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product, tag)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: tag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: ColoredBox(
                      color: colors.surfaceContainerLow,
                      child: FractionallySizedBox(
                        widthFactor: .88,
                        heightFactor: .86,
                        child: ProductPhoto(product.thumbnail, thumbnail: true),
                      ),
                    ),
                  ),
                ),
                Positioned(top: 1, right: 1, child: Heart(product)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              height: 1.25,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            money(product.price),
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 17,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
