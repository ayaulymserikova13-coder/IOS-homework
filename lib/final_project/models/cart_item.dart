import 'product.dart';

class CartItem {
  final Product product;
  final String? size;
  final int quantity;
  const CartItem(this.product, this.size, [this.quantity = 1]);
  double get subtotal => product.price * quantity;
  CartItem withQuantity(int value) => CartItem(product, size, value);
  factory CartItem.fromJson(Map<String, dynamic> json) {
    final count = json['quantity'] as int;
    if (count < 1) throw const FormatException();
    return CartItem(Product.fromJson(json['product']), json['size'], count);
  }
  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'size': size,
    'quantity': quantity,
  };
}
