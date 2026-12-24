import 'package:bluequito_andina_app/features/products/model/product.dart';

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;

  CartItem withQuantity(int value) =>
      CartItem(product: product, quantity: value);
}

// TODO(api): fixed sample cost until Andina confirms delivery prices.
const double deliveryCost = 3.5;

extension CartTotals on List<CartItem> {
  int get units => fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => fold(0, (sum, item) => sum + item.total);
  double get total => isEmpty ? 0 : subtotal + deliveryCost;
}
