import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/account_provider.dart';
import '../models/product.dart';
import '../models/store_order.dart';
import '../theme/app_theme.dart';
import '../widgets/product_photo.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    final orders = account.user == null
        ? <StoreOrder>[]
        : account.storage.orders(account.owner);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: SafeArea(
        child: orders.isEmpty
            ? StoreMessage(
                'No orders yet',
                'Back',
                () => Navigator.pop(context),
                Icons.receipt_long_outlined,
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final number = StoreOrder.displayNumber(
                    orders.length - index,
                  );
                  final date = MaterialLocalizations.of(context)
                      .formatMediumDate(order.date);
                  return ExpansionTile(
                    key: PageStorageKey(order.number),
                    tilePadding: const EdgeInsets.symmetric(vertical: 10),
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: Text(
                      'Order #$number',
                      style: headline.copyWith(fontSize: 21),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text(
                          '$date  ·  ${money(order.total)}',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Demo order confirmed',
                                style: TextStyle(color: colors.primary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    childrenPadding: const EdgeInsets.only(bottom: 20),
                    children: [
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 72,
                                  height: 90,
                                  child: ProductPhoto(
                                    item.product.thumbnail,
                                    thumbnail: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      [
                                        if (item.size != null)
                                          'Size ${item.size}',
                                        'Qty ${item.quantity}',
                                      ].join('  ·  '),
                                      style: TextStyle(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      money(item.subtotal),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total',
                              style: headline.copyWith(fontSize: 22),
                            ),
                          ),
                          Flexible(
                            child: Text(
                              money(order.total),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
