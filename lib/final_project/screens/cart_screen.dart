import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/account_provider.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/product_photo.dart';
import '../widgets/cart_item_tile.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback explore;
  const CartScreen(this.explore, {super.key});
  Future<void> checkout(BuildContext context) async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );
    if (context.mounted && done == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo order created successfully.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final waiting = context.watch<AccountProvider>().restoring;
    final items = cart.items;
    final total = money(cart.totalPrice);
    Widget line(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          fontSize: 16,
          fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
        ),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Expanded(child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping bag')),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: FilledButton(
                  onPressed: waiting ? null : () => checkout(context),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    children: [const Text('Checkout'), Text(total)],
                  ),
                ),
              ),
            ),
      body: items.isEmpty
          ? StoreMessage(
              'Your cart is empty',
              'Continue shopping',
              explore,
              Icons.shopping_bag_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const Divider(height: 32),
              itemBuilder: (_, index) {
                if (index < items.length) return CartItemTile(items[index]);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Order summary', style: headline),
                    const SizedBox(height: 14),
                    line('Subtotal', total),
                    line('Delivery', 'Free'),
                    const Divider(height: 18),
                    line('Total', total, bold: true),
                  ],
                );
              },
            ),
    );
  }
}
