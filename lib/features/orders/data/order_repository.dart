import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/constants/api_urls.dart';
import 'package:bluequito_andina_app/core/common/paged_list.dart';
import 'package:bluequito_andina_app/core/services/network_caller.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// The customer's own orders in the andina API.
class OrderRepository {
  const OrderRepository(this._api);

  final NetworkCaller _api;

  /// Newest first.
  Future<ListPage<Order>> list(int page) async {
    final response = await _api.getRequest(
      AppUrls.orders,
      query: {'page': '$page'},
    );
    final items = [
      for (final json in response.data as List)
        Order.fromJson(json as Map<String, dynamic>),
    ];
    return (items: items, total: response.total ?? items.length);
  }

  Future<Order> get(String number) async {
    final response = await _api.getRequest(AppUrls.order(number));
    return Order.fromJson(response.data as Map<String, dynamic>);
  }
}

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => OrderRepository(ref.watch(networkCallerProvider)),
);
