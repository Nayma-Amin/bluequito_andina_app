import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// The customer's own orders in the andina API.
class OrderRepository {
  const OrderRepository(this._api);

  final NetworkCaller _api;

  /// How many come on each page.
  static const pageSize = 20;

  /// Newest first. [total] counts the orders of all pages.
  Future<({List<Order> orders, int total})> list({int page = 1}) async {
    final response = await _api.getRequest('/orders', query: {'page': '$page'});
    final orders = [
      for (final json in response.data as List)
        Order.fromJson(json as Map<String, dynamic>),
    ];
    return (orders: orders, total: response.total ?? orders.length);
  }

  Future<Order> get(String number) async {
    final response = await _api.getRequest('/orders/$number');
    return Order.fromJson(response.data as Map<String, dynamic>);
  }
}

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref.watch(networkCallerProvider)),
);
