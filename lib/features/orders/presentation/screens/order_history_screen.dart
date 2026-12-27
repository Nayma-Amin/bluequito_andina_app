import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_card.dart';

/// Screen 9. Order history.
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      body: Column(
        children: [
          const CoverHeader(title: 'Mis pedidos'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                18,
                14,
                18,
                BottomNavBar.spaceBelow(context),
              ),
              children: [
                for (final order in orders)
                  OrderCard(
                    order: order,
                    onTap: () => context.go(Routes.orderStatus(order.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
