import 'dart:math' as math;

import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

// TODO(cart): keep it on the phone, or in the account after logging in.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super(const []);

  /// Never adds more than the stock. Returns false when some didn't fit.
  bool add(Product product, {int quantity = 1}) {
    final before = state
        .where((item) => item.product.id == product.id)
        .firstOrNull;
    final wanted = (before?.quantity ?? 0) + quantity;
    final item = CartItem(
      product: product,
      quantity: math.min(wanted, product.stock),
    );
    if (before != null) {
      state = [
        for (final other in state)
          if (other == before) item else other,
      ];
    } else if (item.quantity > 0) {
      state = [...state, item];
    }
    return item.quantity == wanted;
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
