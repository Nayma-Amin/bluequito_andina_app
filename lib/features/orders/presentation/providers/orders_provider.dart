import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/core/common/paged_list.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/orders/data/order_repository.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';

/// The customer's orders, newest first. Starts again when somebody logs in or
/// out.
final ordersProvider =
    StateNotifierProvider<PagedNotifier<Order>, AsyncValue<List<Order>>>((
      ref,
    ) {
      ref.watch(authProvider.select((user) => user?.id));
      return PagedNotifier(
        loadPage: ref.watch(orderRepositoryProvider).list,
        idOf: (order) => order.number,
      );
    });

final orderProvider = FutureProvider.autoDispose.family<Order, String>(
  (ref, number) => ref.watch(orderRepositoryProvider).get(number),
);
