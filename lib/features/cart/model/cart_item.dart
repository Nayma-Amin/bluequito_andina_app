import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
    this.isAvailable = true,
    this.priceBefore,
    this.wasLowered = false,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(json['product'] as Map<String, dynamic>),
    quantity: json['quantity'] as int,
    isAvailable: json['available'] as bool,
  );

  final Product product;
  final int quantity;

  /// False when it ran out or andina hid it. It isn't in the totals.
  final bool isAvailable;

  /// The price they saw, when it isn't today's.
  final double? priceBefore;

  /// The stock is no longer enough for the quantity they chose.
  final bool wasLowered;

  double get total => product.price * quantity;

  /// What changed since they last saw the cart.
  List<String> get notices => [
    if (!isAvailable)
      product.isAvailable ? 'Ya no está disponible' : 'Agotado'
    else ...[
      if (wasLowered) 'Solo hay ${Formatters.units(product.stock)}',
      if (priceBefore case final price?)
        'El precio cambió. Antes: ${Formatters.price(price)}',
    ],
  ];

  CartItem withQuantity(int value) => CartItem(
    product: product,
    quantity: value,
    isAvailable: isAvailable,
    priceBefore: priceBefore,
  );

  CartItem withNotices({double? priceBefore, bool wasLowered = false}) =>
      CartItem(
        product: product,
        quantity: quantity,
        isAvailable: isAvailable,
        priceBefore: priceBefore,
        wasLowered: wasLowered,
      );
}

extension CartTotals on List<CartItem> {
  int get units => _toBuy.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _toBuy.fold(0, (sum, item) => sum + item.total);

  Iterable<CartItem> get _toBuy => where((item) => item.isAvailable);
}
