import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

class ProductPhoto extends StatelessWidget {
  final String url;
  const ProductPhoto(this.url, {super.key});
  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.checkroom_outlined, size: 42));
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
              loadingBuilder: (_, child, loading) => loading == null
                  ? child
                  : const Center(child: CircularProgressIndicator.adaptive()),
            ),
    );
  }
}

class Heart extends StatelessWidget {
  final Product product;
  const Heart(this.product, {super.key});
  @override
  Widget build(BuildContext context) {
    final selected = context.watch<FavoritesProvider>().isFavorite(product.id);
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: selected ? 'Remove from favorites' : 'Save to favorites',
      onPressed: () =>
          context.read<FavoritesProvider>().toggleFavorite(product),
      icon: Icon(
        selected ? Icons.favorite : Icons.favorite_border,
        size: 23,
        color: selected ? colors.primary : colors.onSurface,
        shadows: [Shadow(color: colors.surface, blurRadius: 5)],
      ),
    );
  }
}

class StoreMessage extends StatelessWidget {
  final String title, label;
  final String? subtitle;
  final VoidCallback action;
  final IconData icon;
  const StoreMessage(
    this.title,
    this.label,
    this.action,
    this.icon, {
    this.subtitle,
    super.key,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 52, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: headlineStyle(context),
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(subtitle ?? '', textAlign: TextAlign.center),
            ),
          const SizedBox(height: 20),
          FilledButton(onPressed: action, child: Text(label)),
        ],
      ),
    ),
  );
  TextStyle? headlineStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleLarge;
}
