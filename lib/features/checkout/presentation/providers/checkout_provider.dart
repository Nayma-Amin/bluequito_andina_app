import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/features/cart/presentation/providers/cart_provider.dart';
import 'package:bluequito_andina_app/features/checkout/data/checkout_repository.dart';
import 'package:bluequito_andina_app/features/settings/data/settings_repository.dart';

/// They weren't charged, and can try again.
class NotPaidException implements Exception {
  const NotPaidException(this.message);

  /// What the customer sees.
  final String message;
}

/// Pays for the cart of one customer.
class Checkout {
  Checkout(this._repository, this._cart);

  /// The API allows 300 requests in 15 minutes, the time there is to pay.
  static const _checkEvery = Duration(seconds: 5);

  final CheckoutRepository _repository;
  final CartNotifier _cart;

  /// A payment whose answer never arrived. It may have been charged.
  String? _unanswered;

  /// Ends the wait until the next question to the API.
  Completer<void>? _wait;

  bool get hasUnanswered => _unanswered != null;

  /// Returns the number of the order. Throws a [NotPaidException], or an
  /// ApiException when something isn't right or there is no connection.
  ///
  /// With Payphone, [openPage] shows the page where the card is typed, and
  /// returns false when it can't. [approved] is only for test payments.
  Future<int> pay({
    required double total,
    required Future<bool> Function(Uri page) openPage,
    bool approved = false,
  }) async {
    // Never pays twice: the earlier one is checked first
    if (_unanswered case final id?) {
      final earlier = await _repository.get(id);
      _forget(id);
      if (earlier.orderNumber case final number?) return number;
    }

    await _cart.saveChanges();
    final (:id, :payUrl) = await _repository.start(total);
    _unanswered = id;
    if (payUrl == null) {
      final answer = await _repository.testPayment(id, approved: approved);
      _forget(id);
      if (answer.orderNumber case final number?) return number;
      throw NotPaidException(
        answer.isClosed
            ? 'Se acabó el tiempo para pagar. No te cobramos. Inténtalo otra '
                  'vez.'
            : 'Tu tarjeta fue rechazada. No te cobramos. Inténtalo otra vez.',
      );
    }

    final isOpen = await openPage(payUrl);
    final answer = isOpen ? await _answer(id) : await _repository.cancel(id);
    _forget(id);
    if (answer.orderNumber case final number?) return number;
    throw NotPaidException(
      isOpen
          ? 'El pago no se completó. Inténtalo otra vez.'
          : 'No pudimos abrir la página de pago. Inténtalo otra vez.',
    );
  }

  /// Asks until it was paid or closed. The API closes it when the time ends.
  Future<CheckoutAnswer> _answer(String id) async {
    while (true) {
      final wait = _wait = Completer<void>();
      final timer = Timer(_checkEvery, () {
        if (!wait.isCompleted) wait.complete();
      });
      await wait.future;
      timer.cancel();
      try {
        final answer = await _repository.get(id);
        if (answer.orderNumber != null || answer.isClosed) return answer;
      } on ApiException catch (error) {
        const passing = [
          ApiException.noConnection,
          ApiException.serverError,
          'TOO_MANY_REQUESTS',
        ];
        if (!passing.contains(error.code)) rethrow;
      }
    }
  }

  /// Asks now, for example when they return to the app.
  void checkNow() {
    if (_wait case final wait? when !wait.isCompleted) wait.complete();
  }

  /// The customer doesn't want to pay now. [pay] ends, or gives the order if
  /// it was already paid.
  Future<void> cancel() async {
    if (_unanswered case final id?) {
      await _repository.cancel(id);
      checkNow();
    }
  }

  /// A newer payment may have started while [id] was waiting.
  void _forget(String id) {
    if (_unanswered == id) _unanswered = null;
  }
}

/// Stays after closing the screen, and starts again with another customer.
final checkoutProvider = Provider<Checkout>(
  (ref) => Checkout(
    ref.watch(checkoutRepositoryProvider),
    ref.watch(cartProvider.notifier),
  ),
);

/// Asked each time the screen opens, because it changes when andina's Payphone
/// keys are added to the API.
final isTestPaymentProvider = FutureProvider.autoDispose<bool>(
  (ref) async =>
      (await ref.watch(settingsRepositoryProvider).get()).isTestPayment,
);
