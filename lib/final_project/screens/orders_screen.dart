import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../models/product.dart';
import '../widgets/product_photo.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    final orders = account.storage.orders(account.owner);
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: SafeArea(
        child: orders.isEmpty
            ? StoreMessage(
                'No orders yet',
                'Back to profile',
                () => Navigator.pop(context),
                Icons.receipt_long_outlined,
              )
            : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return ExpansionTile(
                    title: Text('Order #${order.number}'),
                    subtitle: Text(
                      '${MaterialLocalizations.of(context).formatMediumDate(order.date)}  ·  ${money(order.total)}',
                    ),
                    children: [
                      for (final item in order.items)
                        ListTile(
                          leading: SizedBox(
                            width: 48,
                            height: 56,
                            child: ProductPhoto(
                              item.product.thumbnail,
                              thumbnail: true,
                            ),
                          ),
                          title: Text(item.product.title),
                          subtitle: Text(
                            [
                              if (item.size != null) 'Size ${item.size}',
                              'Qty ${item.quantity}',
                              money(item.subtotal),
                            ].join('  ·  '),
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
