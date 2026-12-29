import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/async_content.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/auth/widgets/guest_prompt.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_card.dart';

/// Screen 9. Order history.
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          const CoverHeader(title: 'Mis pedidos'),
          Expanded(
            child: ref.watch(isGuestProvider)
                ? SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      26,
                      54,
                      26,
                      BottomNavBar.spaceBelow(context),
                    ),
                    child: const GuestPrompt(
                      title: 'Ingresa para ver tus pedidos',
                      message: 'Aquí sigues cada compra hasta tu puerta.',
                      next: Routes.orders,
                    ),
                  )
                : const _Orders(),
          ),
        ],
      ),
    );
  }
}

class _Orders extends ConsumerStatefulWidget {
  const _Orders();

  @override
  ConsumerState<_Orders> createState() => _OrdersState();
}

class _OrdersState extends ConsumerState<_Orders> {
  /// Loads the next page before the end is reached.
  static const _loadBefore = 600.0;

  @override
  void initState() {
    super.initState();
    // Shows a new order, or a status that changed in the panel
    ref.read(ordersProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(ordersProvider.notifier);
    final padding = EdgeInsets.fromLTRB(
      18,
      14,
      18,
      BottomNavBar.spaceBelow(context),
    );
    return AsyncContent(
      state: ref.watch(ordersProvider),
      onRetry: notifier.retry,
      loading: ListView(
        padding: padding,
        children: const [
          LoadingShape(height: 150),
          SizedBox(height: 12),
          LoadingShape(height: 150),
        ],
      ),
      builder: (orders) => orders.isEmpty
          ? StatusMessage(
              title: 'Todavía no tienes pedidos',
              message: 'Cuando compres, aquí verás cada pedido.',
              actionLabel: 'Ver productos',
              onAction: () => context.go(Routes.productList),
            )
          : RefreshIndicator(
              color: AppTheme.navy,
              backgroundColor: Colors.white,
              onRefresh: notifier.refresh,
              child: NotificationListener<ScrollNotification>(
                onNotification: (scroll) {
                  if (scroll.metrics.extentAfter < _loadBefore) {
                    notifier.loadMore();
                  }
                  return false;
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: padding,
                  itemCount: orders.length,
                  itemBuilder: (_, i) => OrderCard(
                    order: orders[i],
                    onTap: () =>
                        context.go(Routes.orderStatus('${orders[i].number}')),
                  ),
                ),
              ),
            ),
    );
  }
}
