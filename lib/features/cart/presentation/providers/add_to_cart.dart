import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/cart/presentation/widgets/cart_panel.dart';
import 'package:bluequito_andina_app/features/products/model/product.dart';

/// Adds [product] and tells the customer, also when there isn't enough stock.
Future<void> addToCart(WidgetRef ref, Product product) async {
  final addedAll = await _add(ref, product, 1);
  if (addedAll == null) return;
  ToastManager.show(
    addedAll ? '${product.name} está en tu carrito' : _notEnough(product),
  );
}

/// Adds [product] and shows the cart over the current screen.
Future<void> addAndShowCart(
  BuildContext context,
  WidgetRef ref,
  Product product, {
  required int quantity,
}) async {
  final addedAll = await _add(ref, product, quantity);
  if (addedAll == null || !context.mounted) return;
  // Not awaited: the product is already added while the cart is open
  showCartPanel(
    context,
    ref,
    message: addedAll ? null : _notEnough(product),
  );
}

/// `null` when the cart couldn't be opened, and then it says why.
Future<bool?> _add(WidgetRef ref, Product product, int quantity) async {
  try {
    return await ref
        .read(cartProvider.notifier)
        .add(product, quantity: quantity);
  } on ApiException catch (error) {
    ToastManager.show(error.message);
    return null;
  }
}

String _notEnough(Product product) =>
    'Solo hay ${Formatters.units(product.stock)} de ${product.name}';
