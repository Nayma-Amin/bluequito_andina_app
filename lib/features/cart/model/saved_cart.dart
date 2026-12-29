/// [price] is the one they last saw.
typedef CartLine = ({String productId, int quantity, double price});

/// The cart as it's kept on the phone. Names, photos and today's prices are
/// asked to the API again.
class SavedCart {
  const SavedCart({this.userId, this.isPending = false, this.lines = const []});

  factory SavedCart.fromJson(Map<String, dynamic> json) => SavedCart(
    userId: json['userId'] as String?,
    isPending: json['isPending'] as bool,
    lines: [
      for (final line in json['lines'] as List)
        (
          productId: line['productId'] as String,
          quantity: line['quantity'] as int,
          price: (line['price'] as num).toDouble(),
        ),
    ],
  );

  /// `null` for a visitor's cart.
  final String? userId;

  /// The account doesn't have the last changes yet.
  final bool isPending;
  final List<CartLine> lines;

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'isPending': isPending,
    'lines': [
      for (final line in lines)
        {
          'productId': line.productId,
          'quantity': line.quantity,
          'price': line.price,
        },
    ],
  };
}
