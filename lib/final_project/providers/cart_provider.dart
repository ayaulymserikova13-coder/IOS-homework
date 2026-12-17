import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final StorageService storage;
  List<CartItem> _items;
  CartProvider(this.storage)
    : _items = storage.items('cart', CartItem.fromJson);
  List<CartItem> get items => List.unmodifiable(_items);
  int get totalQuantity => _items.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => _items.fold(0.0, (sum, i) => sum + i.subtotal);
  void _update(List<CartItem> next) {
    _items = next;
    storage.save('cart', next);
    notifyListeners();
  }

  void addItem(Product product, [String? size]) {
    if (product.sizes.isNotEmpty && !product.sizes.contains(size)) return;
    for (final item in _items) {
      if (item.product.id == product.id && item.size == size) {
        increaseQuantity(item);
        return;
      }
    }
    _update([..._items, CartItem(product, size)]);
  }

  void removeItem(CartItem item) =>
      _update(_items.where((i) => i != item).toList());
  void _change(CartItem item, int delta) => _update([
    for (final i in _items)
      if (i == item) i.withQuantity(i.quantity + delta) else i,
  ]);
  void increaseQuantity(CartItem item) => _change(item, 1);
  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) _change(item, -1);
  }

  void clearCart() => _update([]);
}
