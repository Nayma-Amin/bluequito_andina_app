import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/models/api_response.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';

/// The number of the order, only after paying. [isClosed] means it was
/// cancelled or rejected, or the time to pay ended.
typedef CheckoutAnswer = ({String id, int? orderNumber, bool isClosed});

/// [payUrl] is the page where the card is typed. Without one, the payment is
/// simulated.
typedef StartedCheckout = ({String id, Uri? payUrl});

/// Payments in the andina API.
class CheckoutRepository {
  const CheckoutRepository(this._api);

  final NetworkCaller _api;

  /// Holds the products of the cart for some minutes, and closes an earlier
  /// checkout that wasn't paid. [total] is the one they saw.
  Future<StartedCheckout> start(double total) async {
    final response = await _api.postRequest(
      AppUrls.checkout,
      body: {'channel': 'app', 'expectedTotal': total},
    );
    final data = response.data as Map<String, dynamic>;
    final payUrl = data['payUrl'] as String?;
    return (
      id: data['id'] as String,
      payUrl: payUrl == null ? null : Uri.parse(payUrl),
    );
  }

  Future<CheckoutAnswer> get(String id) async =>
      _read(await _api.getRequest(AppUrls.checkoutById(id)));

  /// One that was already paid stays paid.
  Future<CheckoutAnswer> cancel(String id) async =>
      _read(await _api.postRequest(AppUrls.cancelCheckout(id)));

  /// Only while testing. The card is never sent.
  Future<CheckoutAnswer> testPayment(
    String id, {
    required bool approved,
  }) async => _read(
    await _api.postRequest(
      AppUrls.testPayment(id),
      body: {'approved': approved},
    ),
  );

  CheckoutAnswer _read(ApiResponse response) {
    final data = response.data as Map<String, dynamic>;
    return (
      id: data['id'] as String,
      orderNumber: data['orderNumber'] as int?,
      isClosed: data['status'] == 'released',
    );
  }
}

final checkoutRepositoryProvider = Provider<CheckoutRepository>(
  (ref) => CheckoutRepository(ref.watch(networkCallerProvider)),
);
