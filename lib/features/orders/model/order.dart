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

/// A product as it was on the day of purchase, with today's photo.
class OrderItem {
  const OrderItem({
    required this.name,
    required this.quantity,
    required this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    name: json['name'] as String,
    quantity: json['quantity'] as int,
    image: json['image'] as String?,
  );

  final String name;
  final int quantity;
  final String? image;
}

class Order {
  const Order({
    required this.number,
    required this.status,
    required this.dates,
    required this.items,
    required this.total,
    required this.address,
    this.cancelledOn,
    this.cancelReason,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final contact = json['contact'] as Map<String, dynamic>?;
    return Order(
      number: json['number'] as int,
      status: OrderStatus.values.byName(json['status'] as String),
      dates: {
        for (final step in OrderStatus.values)
          step: ?_inEcuador(json['${step.name}At']),
      },
      items: [
        for (final item in json['items'] as List)
          OrderItem.fromJson(item as Map<String, dynamic>),
      ],
      total: (json['total'] as num).toDouble(),
      address: contact == null
          ? ''
          : '${contact['street']}, ${contact['city']}',
      cancelledOn: _inEcuador(json['cancelledAt']),
      cancelReason: json['cancelReason'] as String?,
    );
  }

  /// The API sends UTC. Ecuador is 5 hours behind, all year.
  static DateTime? _inEcuador(Object? value) => value is String
      ? DateTime.parse(value).toUtc().subtract(const Duration(hours: 5))
      : null;

  final int number;
  final OrderStatus status;

  /// When each step was reached.
  final Map<OrderStatus, DateTime> dates;
  final List<OrderItem> items;

  /// What was paid, with the delivery.
  final double total;
  final String address;

  /// Set when andina cancels the order. [status] stays at its last step.
  final DateTime? cancelledOn;

  /// Why andina cancelled it, in their own words.
  final String? cancelReason;

  bool get isCancelled => cancelledOn != null;

  int get units => items.fold(0, (sum, item) => sum + item.quantity);
}
