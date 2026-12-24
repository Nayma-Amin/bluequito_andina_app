import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_card.dart';

/// Screen 9. Order history.
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppTheme.backgroundSoft,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: topInset + 190,
            child: MountainBackground(
              sky: AppTheme.navy,
              layers: [
                RidgeLayer(
                  top: topInset + 40,
                  amplitude: 100,
                  color: AppTheme.teal,
                  shape: RidgeShape.hills,
                ),
                RidgeLayer(
                  top: topInset + 80,
                  amplitude: 80,
                  color: AppTheme.deepTeal,
                ),
                RidgeLayer(
                  top: topInset + 130,
                  amplitude: 60,
                  color: AppTheme.backgroundSoft,
                  shape: RidgeShape.foothills,
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(24, topInset + 12, 24, 14),
                  child: Text(
                    'Mis pedidos',
                    style: AppTextStyles.display.copyWith(color: Colors.white),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      14,
                      16,
                      14,
                      BottomNavBar.spaceBelow(context),
                    ),
                    children: [
                      for (final order in orders)
                        OrderCard(
                          order: order,
                          onTap: () =>
                              context.go(Routes.orderStatus(order.id)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
