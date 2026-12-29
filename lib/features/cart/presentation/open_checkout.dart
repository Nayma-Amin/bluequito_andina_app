import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/cart/model/cart.dart';

/// Tells the customer when a product has to be removed first.
bool checkCanBeBought(Cart cart) {
  if (cart.canBeBought) return true;
  ToastManager.show('Quita los productos que no están disponibles');
  return false;
}

/// A visitor is asked to log in first.
void openCheckout(BuildContext context, WidgetRef ref) {
  if (ref.read(isGuestProvider)) {
    showGuestSheet(
      context,
      title: 'Ingresa para pagar',
      message: 'Tu carrito te espera.',
      next: Routes.checkout,
    );
  } else {
    context.push(Routes.checkout);
  }
}
