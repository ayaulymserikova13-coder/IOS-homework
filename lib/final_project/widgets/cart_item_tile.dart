import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import 'product_photo.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;
  const CartItemTile(this.item, {super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 88,
              height: 108,
              child: ProductPhoto(item.product.thumbnail),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (item.size != null) Text('Size  ${item.size}'),
                  Text(money(item.product.price)),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => cart.removeItem(item),
            ),
            IconButton(
              tooltip: 'Decrease',
              icon: const Icon(Icons.remove),
              onPressed: item.quantity == 1
                  ? null
                  : () => cart.decreaseQuantity(item),
            ),
            Text('${item.quantity}'),
            IconButton(
              tooltip: 'Increase',
              icon: const Icon(Icons.add),
              onPressed: () => cart.increaseQuantity(item),
            ),
            Text(
              money(item.subtotal),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
