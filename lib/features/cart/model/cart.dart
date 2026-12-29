import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';

/// The products they want to buy, with today's prices and stock.
class Cart {
  const Cart({required this.items, required double deliveryCost})
    : _deliveryCost = deliveryCost;

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
    items: [
      for (final item in json['items'] as List)
        CartItem.fromJson(item as Map<String, dynamic>),
    ],
    deliveryCost: (json['deliveryCost'] as num).toDouble(),
  );

  final List<CartItem> items;
  final double _deliveryCost;

  int get units => items.units;
  double get subtotal => items.subtotal;

  /// 0 when there is nothing to deliver.
  double get deliveryCost => units == 0 ? 0 : _deliveryCost;
  double get total => subtotal + deliveryCost;

  bool get canBeBought =>
      items.isNotEmpty && items.every((item) => item.isAvailable);

  Cart withItems(List<CartItem> value) =>
      Cart(items: value, deliveryCost: _deliveryCost);
}
