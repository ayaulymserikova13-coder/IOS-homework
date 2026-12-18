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
    final width = (MediaQuery.sizeOf(context).width * .3).clamp(80.0, 155.0);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: width,
          height: width * 1.32,
          child: ProductPhoto(item.product.thumbnail, thumbnail: true),
        ),
        const SizedBox(width: 14),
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
              if (item.size != null)
                Text(
                  'Size  ${item.size}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 6),
              Text(
                money(item.product.price),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Decrease',
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: item.quantity == 1
                            ? null
                            : () => context
                                  .read<CartProvider>()
                                  .decreaseQuantity(item),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        tooltip: 'Increase',
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () =>
                            context.read<CartProvider>().increaseQuantity(item),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () =>
                        context.read<CartProvider>().removeItem(item),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
