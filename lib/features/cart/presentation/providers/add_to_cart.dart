import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

/// Adds [product] and tells the customer, also when there isn't enough stock.
void addToCart(WidgetRef ref, Product product, {int quantity = 1}) {
  final addedAll = ref
      .read(cartProvider.notifier)
      .add(product, quantity: quantity);
  ToastManager.show(
    addedAll
        ? '${product.name} está en tu carrito'
        : 'Solo hay ${Formatters.units(product.stock)} de ${product.name}',
  );
}
