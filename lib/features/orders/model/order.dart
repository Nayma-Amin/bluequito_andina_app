import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';

/// Same steps the admin panel uses.
enum OrderStatus {
  received('Recibido', 'Recibimos tu pedido'),
  preparing('En preparación', 'Preparamos tu pedido'),
  onTheWay('En camino', 'Tu pedido va en camino'),
  delivered('Entregado', 'Tu pedido fue entregado');

  const OrderStatus(this.label, this.message);

  final String label;

  /// Title on the order status screen.
  final String message;
}

class Order {
  const Order({
    required this.id,
    required this.date,
    required this.status,
    required this.items,
    required this.address,
  });

  final String id;
  final DateTime date;
  final OrderStatus status;
  final List<CartItem> items;
  final String address;
}
