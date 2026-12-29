import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/orders/data/order_repository.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// The customer's orders loaded so far, newest first.
class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  OrdersNotifier(this._repository) : super(const AsyncLoading()) {
    refresh();
  }

  final OrderRepository _repository;

  /// The last request. An answer to an earlier one is ignored.
  int _request = 0;
  bool _hasMore = false;
  bool _isLoadingMore = false;

  /// Starts again with the newest. When it fails, the earlier ones stay.
  Future<void> refresh() async {
    final request = ++_request;
    _isLoadingMore = false;
    try {
      final page = await _repository.list();
      if (!mounted || request != _request) return;
      _hasMore = page.orders.length < page.total;
      state = AsyncData(page.orders);
    } catch (error, stack) {
      if (!mounted || request != _request || state.hasValue) return;
      state = AsyncError(error, stack);
    }
  }

  void retry() {
    state = const AsyncLoading();
    refresh();
  }

  /// Puts the newest details of one order in the list.
  void update(Order order) {
    final orders = state.value;
    if (orders == null) return;
    state = AsyncData([
      for (final other in orders)
        if (other.number == order.number) order else other,
    ]);
  }

  Future<void> loadMore() async {
    final before = state.value;
    if (before == null || !_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    final request = _request;
    try {
      final page = await _repository.list(
        page: before.length ~/ OrderRepository.pageSize + 1,
      );
      if (!mounted || request != _request) return;
      // A new order meanwhile moves the others one place
      final known = {for (final order in before) order.number};
      final orders = [
        ...before,
        for (final order in page.orders)
          if (!known.contains(order.number)) order,
      ];
      _hasMore = orders.length > before.length && orders.length < page.total;
      state = AsyncData(orders);
    } catch (_) {
      // Pulling down loads them again
      if (request == _request) _hasMore = false;
    } finally {
      if (request == _request) _isLoadingMore = false;
    }
  }
}

/// Starts again when somebody logs in or out.
final ordersProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<Order>>>((ref) {
      ref.watch(authProvider.select((user) => user?.id));
      return OrdersNotifier(ref.watch(orderRepositoryProvider));
    });

final orderProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, number) => ref.watch(orderRepositoryProvider).get(number),
);
