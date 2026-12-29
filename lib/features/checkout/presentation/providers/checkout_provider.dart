import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/checkout/data/checkout_repository.dart';

/// They weren't charged, and can try again.
class NotPaidException implements Exception {
  const NotPaidException(this.message);

  /// What the customer sees.
  final String message;
}

/// Pays for the cart of one customer.
class Checkout {
  Checkout(this._repository, this._cart);

  final CheckoutRepository _repository;
  final CartNotifier _cart;

  /// A payment whose answer never arrived. It may have been charged.
  String? _unanswered;

  bool get hasUnanswered => _unanswered != null;

  /// Returns the number of the order. Throws a [NotPaidException], or an
  /// ApiException when something isn't right or there is no connection.
  Future<int> pay({required double total, required bool approved}) async {
    // Never pays twice: the earlier one is checked first
    if (_unanswered case final id?) {
      final earlier = await _repository.get(id);
      _unanswered = null;
      if (earlier.orderNumber case final number?) return number;
    }

    await _cart.saveChanges();
    final id = await _repository.start(total);
    _unanswered = id;
    final answer = await _repository.testPayment(id, approved: approved);
    _unanswered = null;

    if (answer.orderNumber case final number?) return number;
    throw NotPaidException(
      answer.isClosed
          ? 'Se acabó el tiempo para pagar. No te cobramos. Inténtalo otra vez.'
          : 'Tu tarjeta fue rechazada. No te cobramos. Inténtalo otra vez.',
    );
  }
}

/// Stays after closing the screen, and starts again with another customer.
final checkoutProvider = Provider<Checkout>(
  (ref) => Checkout(
    ref.watch(checkoutRepositoryProvider),
    ref.watch(cartProvider.notifier),
  ),
);
