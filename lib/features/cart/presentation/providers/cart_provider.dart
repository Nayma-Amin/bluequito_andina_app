import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

// TODO(api): sample cart, so every screen can be seen without adding products.
List<CartItem> _sampleCart() {
  CartItem item(String id, int quantity) => CartItem(
    product: dummyProducts.firstWhere((p) => p.id == id),
    quantity: quantity,
  );
  return [
    item('estres-ansiedad', 1),
    item('set-cebolla-biotina', 1),
    item('cafe-molido', 1),
  ];
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super(_sampleCart());

  void add(Product product, {int quantity = 1}) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index < 0) {
      state = [...state, CartItem(product: product, quantity: quantity)];
    } else {
      setQuantity(product.id, state[index].quantity + quantity);
    }
  }

  void setQuantity(String productId, int quantity) {
    state = [
      for (final item in state)
        if (item.product.id == productId) item.withQuantity(quantity) else item,
    ];
  }

  void remove(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);
