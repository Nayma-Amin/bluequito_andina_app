import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/utils/ecuador_time.dart';

/// A message in the notifications list, about an order or an offer.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.isOffer,
    required this.title,
    required this.body,
    required this.date,
    this.orderNumber,
    this.productId,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        isOffer: json['type'] == 'offer',
        title: json['title'] as String,
        body: json['body'] as String,
        date: inEcuador(json['createdAt'] as String),
        orderNumber: json['orderNumber'] as int?,
        productId: json['productId'] as String?,
      );

  final String id;
  final bool isOffer;
  final String title;
  final String body;
  final DateTime date;
  final int? orderNumber;
  final String? productId;

  /// The screen it opens. An offer without a product opens Home.
  String get route => switch (this) {
    AppNotification(orderNumber: final number?) => Routes.orderStatus(
      '$number',
    ),
    AppNotification(productId: final id?) => Routes.productDetail(id),
    _ => Routes.home,
  };
}
