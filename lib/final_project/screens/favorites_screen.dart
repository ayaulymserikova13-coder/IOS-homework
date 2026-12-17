import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/product_photo.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback explore;
  const FavoritesScreen(this.explore, {super.key});
  @override
  Widget build(BuildContext context) {
    final items = context.watch<FavoritesProvider>().favorites;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Text('${items.length} saved'),
          ),
        ],
      ),
      body: items.isEmpty
          ? StoreMessage(
              'Your wishlist is empty',
              'Explore collection',
              explore,
              Icons.favorite_border,
              subtitle: 'Save pieces you love and find them here.',
            )
          : CustomScrollView(slivers: [ProductGrid(items, 'favorites')]),
    );
  }
}
