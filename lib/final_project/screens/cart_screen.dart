import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/account_provider.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';
import '../widgets/product_photo.dart';
import '../widgets/cart_item_tile.dart';
import 'checkout_screen.dart';
import 'orders_screen.dart';
import 'sign_in_screen.dart';
import '../models/store_order.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback explore;
  const CartScreen(this.explore, {super.key});
  Future<void> checkout(BuildContext context) async {
    final account = context.read<AccountProvider>();
    if (account.user != null && !account.verified) {
      if (!await checkSession(context) || !context.mounted) return;
    }
    if (account.user == null) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
      if (!context.mounted || account.user == null) return;
      final cart = context.read<CartProvider>();
      bool busy = false;
      final transferred = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => StatefulBuilder(
          builder: (context, refresh) => PopScope(
            canPop: !busy,
            child: AlertDialog(
              title: const Text('Add guest items to your shopping bag?'),
              actions: [
                TextButton(
                  onPressed: busy ? null : () => Navigator.pop(context),
                  child: const Text('Keep separate'),
                ),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          if (busy) return;
                          refresh(() => busy = true);
                          final saved = await cart.addGuestItems();
                          if (context.mounted) Navigator.pop(context, saved);
                        },
                  child: Text(busy ? 'Adding…' : 'Add items'),
                ),
              ],
            ),
          ),
        ),
      );
      if (!context.mounted || transferred == null) return;
      if (!transferred) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not complete the transfer. Please check your bag.',
            ),
          ),
        );
        return;
      }
    }
    final user = account.user;
    if (!context.mounted ||
        user == null ||
        context.read<CartProvider>().items.isEmpty) {
      return;
    }
    final order = await Navigator.push<StoreOrder>(
      context,
      MaterialPageRoute(builder: (_) => CheckoutScreen(userId: user.id)),
    );
    if (!context.mounted || order == null || account.user?.id != user.id) {
      return;
    }
    final number = StoreOrder.displayNumber(
      account.storage.orders(account.owner).length,
    );
    final showOrders = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.check_circle_outline,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: const Text('Order confirmed', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order #$number',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              money(order.total),
              textAlign: TextAlign.center,
              style: headline,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your order has been saved.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Continue shopping'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('My orders'),
            ),
          ],
        ),
        scrollable: true,
      ),
    );
    if (!context.mounted) return;
    if (showOrders == true) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
      );
    } else if (showOrders == false) {
      explore();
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
