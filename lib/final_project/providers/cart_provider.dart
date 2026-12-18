import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final StorageService storage;
  List<CartItem> _items = [];
  String _owner = '';
  CartProvider(this.storage, {String owner = 'guest'}) {
    selectOwner(owner);
  }
  void selectOwner(String owner) {
    _owner = owner;
    _items = storage.items('cart.$owner', CartItem.fromJson);
    notifyListeners();
  }

  List<CartItem> get items => List.unmodifiable(_items);
  int get totalQuantity => _items.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => _items.fold(0.0, (sum, i) => sum + i.subtotal);
  void _update(List<CartItem> next) {
    _items = next;
    storage.save('cart.$_owner', next);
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

  Future<bool> addGuestItems() async {
    if (_owner == 'guest') return false;
    await storage.pending;
    if (!await storage.finishTransfer()) return false;
    final guest = storage.items('cart.guest', CartItem.fromJson);
    if (guest.isEmpty) return false;
    final owner = _owner;
    final merged = [..._items];
    for (final item in guest) {
      final index = merged.indexWhere(
        (line) => line.product.id == item.product.id && line.size == item.size,
      );
      if (index < 0) {
        merged.add(item);
      } else {
        final line = merged[index];
        merged[index] = line.withQuantity(line.quantity + item.quantity);
      }
    }
    final saved = await storage.transfer(owner, merged);
    if (owner != _owner) return false;
    selectOwner(owner);
    return saved;
  }
}
