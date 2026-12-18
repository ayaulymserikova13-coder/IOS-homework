import '../providers/account_provider.dart';
import '../models/store_order.dart';
import '../theme/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../models/product.dart';
import 'sign_in_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final int userId;
  const CheckoutScreen({required this.userId, super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutState();
}

class _CheckoutState extends State<CheckoutScreen> {
  final form = GlobalKey<FormState>();
  bool saving = false;
  Future<void> submit() async {
    if (saving || form.currentState?.validate() != true) return;
    final cart = context.read<CartProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm order?'),
        content: Text(
          '${cart.totalQuantity} items · ${money(cart.totalPrice)}\nNo payment or delivery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final account = context.read<AccountProvider>();
    if (account.user?.id != widget.userId) {
      Navigator.pop(context);
      return;
    }
    setState(() => saving = true);
    if (!await checkSession(context, refresh: true)) {
      if (!mounted) return;
      setState(() => saving = false);
      if (account.user == null) Navigator.pop(context);
      return;
    }
    if (!mounted || account.user?.id != widget.userId) return;
    final order = StoreOrder.snapshot(cart.items);
    final saved = await account.storage.saveOrder(account.owner, order);
    if (saved) cart.clearCart();
    if (!mounted) return;
    if (!saved) {
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save this order. Your bag is unchanged.'),
        ),
      );
      return;
    }
    Navigator.pop(context, order);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Enter your delivery details', style: headline),
              const SizedBox(height: 10),
              const Text('Use sample details only.'),
              for (final label in ['Name', 'Phone', 'Address'])
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: TextFormField(
                    initialValue: label == 'Name'
                        ? context.read<AccountProvider>().displayName
                        : null,
                    decoration: InputDecoration(labelText: label),
                    keyboardType: label == 'Phone'
                        ? TextInputType.phone
                        : TextInputType.text,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.length < 2) {
                        return 'Enter your ${label.toLowerCase()}';
                      }
                      if (label == 'Phone' &&
                          !RegExp(
                            r'^\+?\d{7,15}$',
                          ).hasMatch(text.replaceAll(RegExp(r'[ ()-]'), ''))) {
                        return 'Enter 7–15 digits';
                      }
                      return null;
                    },
                  ),
                ),
              const SizedBox(height: 24),
              const Divider(height: 28),
              Text(
                'Total   ${money(context.watch<CartProvider>().totalPrice)}',
                style: headline.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: saving ? null : submit,
                child: Text(saving ? 'Saving…' : 'Review order'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
