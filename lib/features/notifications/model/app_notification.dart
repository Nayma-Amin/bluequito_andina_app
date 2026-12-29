/// A message in the notifications list. It opens an order, or the product of
/// an offer when it has one.
class AppNotification {
  const AppNotification.order({
    required this.title,
    required this.body,
    required this.date,
    required String this.orderId,
  }) : productId = null;

  const AppNotification.offer({
    required this.title,
    required this.body,
    required this.date,
    this.productId,
  }) : orderId = null;

  final String title;
  final String body;
  final DateTime date;
  final String? orderId;
  final String? productId;
}
