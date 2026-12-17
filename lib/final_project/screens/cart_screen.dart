import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../models/product.dart';
import '../widgets/product_photo.dart';
import '../widgets/cart_item_tile.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback explore;
  const CartScreen(this.explore, {super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping cart')),
      body: items.isEmpty
          ? StoreMessage(
              'Your cart is empty',
              'Continue Shopping',
              explore,
              Icons.shopping_bag_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const Divider(height: 28),
              itemBuilder: (_, index) {
                if (index < items.length) return CartItemTile(items[index]);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Subtotal (${cart.totalQuantity})   ${money(cart.totalPrice)}',
                    ),
                    const Text('Delivery   Free'),
                    const SizedBox(height: 12),
                    Text(
                      'Total   ${money(cart.totalPrice)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        final done = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CheckoutScreen(),
                          ),
                        );
                        if (context.mounted && done == true) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Demo order created successfully.'),
                            ),
                          );
                        }
                      },
                      child: const Text('Checkout'),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
