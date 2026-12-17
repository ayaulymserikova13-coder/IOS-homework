import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../models/product.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutState();
}

class _CheckoutState extends State<CheckoutScreen> {
  final form = GlobalKey<FormState>();
  Future<void> submit() async {
    if (form.currentState?.validate() != true) return;
    final cart = context.read<CartProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm demo order?'),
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
    cart.clearCart();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Checkout')),
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Demo order only. Use sample details. Nothing is sent or charged.',
            ),
            for (final label in ['Name', 'Phone', 'Address'])
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: TextFormField(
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
                        !RegExp(r'^\+?\d{7,15}$')
                            .hasMatch(text.replaceAll(RegExp(r'[ ()-]'), ''))) {
                      return 'Enter 7–15 digits';
                    }
                    return null;
                  },
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(onPressed: submit, child: const Text('Review order')),
          ],
        ),
      ),
    ),
  );
}
