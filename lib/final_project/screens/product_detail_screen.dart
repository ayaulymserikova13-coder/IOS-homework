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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? colors.surface
              : Colors.transparent,
        ),
        actions: [Heart(p), const SizedBox(width: 6)],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: FilledButton.icon(
            onPressed: add,
            icon: const Icon(Icons.shopping_bag_outlined),
            label: const Text('Add to Cart'),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: (MediaQuery.sizeOf(context).height * .49).clamp(
                230.0,
                560.0,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: photos.length,
                    onPageChanged: (i) => setState(() => page = i),
                    itemBuilder: (_, i) {
                      final photo = ProductPhoto(photos[i]);
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              body: SafeArea(
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    InteractiveViewer(
                                      maxScale: 5,
                                      child: ProductPhoto(photos[i]),
                                    ),
                                    const Positioned(
                                      left: 6,
                                      top: 6,
                                      child: CloseButton(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        child: i == 0
                            ? Hero(tag: widget.tag, child: photo)
                            : photo,
                      );
                    },
                  ),
                ],
              ),
            ),
            if (photos.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    for (int i = 0; i < photos.length; i++)
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: page == i
                            ? colors.primary
                            : colors.outlineVariant,
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categories[p.category] ?? 'CHIC',
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  Text(p.title, style: headline),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          money(p.price),
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                      if (p.rating != null) Text('★ ${p.rating}'),
                    ],
                  ),
                  const Divider(height: 26),
                  if (p.sizes.isNotEmpty) ...[
                    Row(
                      children: [
                        const Expanded(child: Text('Select size')),
                        TextButton(
                          onPressed: () => guide(p),
                          child: const Text('Size guide'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final s in p.sizes)
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(48, 42),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              backgroundColor: size == s
                                  ? colors.primary
                                  : null,
                              foregroundColor: size == s
                                  ? colors.onPrimary
                                  : colors.onSurface,
                            ),
                            onPressed: () => setState(() => size = s),
                            child: Text(s),
                          ),
                      ],
                    ),
                    const Divider(height: 28),
                  ],
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    shape: const Border(),
                    title: const Text('Product details'),
                    childrenPadding: const EdgeInsets.only(bottom: 14),
                    children: [
                      Text(p.description, style: const TextStyle(height: 1.6)),
                    ],
                  ),
                  const Divider(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void guide(Product p) {
    final shoes = p.category == 'womens-shoes';
    final measurements = shoes
        ? ['23', '23.5', '24', '24.5', '25', '25.5']
        : ['78–82', '82–86', '86–92', '92–98', '98–104'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Size guide', style: headline),
              const SizedBox(height: 12),
              const Text('Demo sizes and approximate measurements only.'),
              Table(
                children: [
                  for (int i = -1; i < p.sizes.length; i++)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            i < 0 ? (shoes ? 'EU size' : 'Size') : p.sizes[i],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            i < 0
                                ? (shoes ? 'Foot length (cm)' : 'Bust (cm)')
                                : measurements[i],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
