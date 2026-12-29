import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';

/// Same steps the admin panel uses.
enum OrderStatus {
  received('Recibido', 'Recibimos tu pedido'),
  preparing('En preparación', 'Preparamos tu pedido', 'Preparación'),
  onTheWay('En camino', 'Tu pedido va en camino'),
  delivered('Entregado', 'Tu pedido fue entregado');

  const OrderStatus(this.label, this.message, [this._shortLabel]);

  final String label;

  /// Title on the order status screen.
  final String message;

  final String? _shortLabel;

  /// Fits under a stop on the gold curve.
  String get shortLabel => _shortLabel ?? label;
}

class Order {
  const Order({
    required this.id,
    required this.statusDates,
    required this.status,
    required this.items,
    required this.deliveryCost,
    required this.address,
    this.cancelledOn,
    this.cancelReason,
  });

  final String id;

  /// When each status was reached, in the order of [OrderStatus].
  final List<DateTime> statusDates;
  final OrderStatus status;
  final List<CartItem> items;
  final double deliveryCost;
  final String address;

  /// Set when andina cancels the order. [status] stays at its last step.
  final DateTime? cancelledOn;

  /// Why andina cancelled it, in their own words.
  final String? cancelReason;

  double get total => items.subtotal + deliveryCost;

  bool get isCancelled => cancelledOn != null;

  /// When the customer bought.
  DateTime get date => statusDates.first;

  /// Null when the order hasn't reached [step] yet.
  DateTime? dateOf(OrderStatus step) =>
      step.index < statusDates.length ? statusDates[step.index] : null;
}
