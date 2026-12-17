import 'cart_item.dart';

class StoreOrder {
  final String number;
  final DateTime date;
  final List<CartItem> items;
  final double total;
  const StoreOrder(this.number, this.date, this.items, this.total);
  factory StoreOrder.snapshot(List<CartItem> items) {
    final now = DateTime.now();
    return StoreOrder(
      now.microsecondsSinceEpoch.toString(),
      now,
      List.unmodifiable(items),
      items.fold<double>(0, (sum, item) => sum + item.subtotal),
    );
  }
  factory StoreOrder.fromJson(Map<String, dynamic> json) => StoreOrder(
    json['number'],
    DateTime.parse(json['date']),
    [for (final item in json['items']) CartItem.fromJson(item)],
    (json['total'] as num).toDouble(),
  );
  Map<String, dynamic> toJson() => {
    'number': number,
    'date': date.toIso8601String(),
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
  };
}
