import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/mountain_background.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_card.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_trail.dart';

/// Screen 8. Order confirmation and status.
class OrderStatusScreen extends ConsumerWidget {
  const OrderStatusScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId));
    if (order == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const CustomAppBar(title: 'Pedido'),
              Expanded(
                child: Center(
                  child: Text(
                    'No encontramos este pedido.',
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            MountainBackground(
              sky: AppTheme.aqua,
              sun: Sun(
                x: .86,
                y: MediaQuery.paddingOf(context).top + 42,
                radius: 30,
              ),
              layers: const [
                RidgeLayer(
                  top: 170,
                  amplitude: 190,
                  color: AppTheme.ridgeFar,
                  facetColor: Color(0xFFA3E4EC),
                ),
                RidgeLayer(
                  top: 290,
                  amplitude: 170,
                  color: AppTheme.ridgeNear,
                  shape: RidgeShape.hills,
                ),
                RidgeLayer(
                  top: 410,
                  amplitude: 120,
                  color: AppTheme.teal,
                  shape: RidgeShape.foothills,
                ),
              ],
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 90, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RoundIconButton(
                            icon: AssetConst.back,
                            label: 'Volver',
                            background: Colors.white,
                            onTap: () => goBack(context),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Pedido #${order.id} confirmado',
                            style: AppTextStyles.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            order.status.message,
                            style: AppTextStyles.display,
                          ),
                        ],
                      ),
                    ),
                    OrderTrail(status: order.status),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            _OrderSummary(order: order),
          ],
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        22,
        22,
        BottomNavBar.spaceBelow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: OrderThumbs(items: order.items)),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Pagado', style: AppTextStyles.bodySmall),
                  Text(
                    Formatters.price(order.items.total),
                    style: AppTextStyles.labelLarge.copyWith(fontSize: 20),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const AppIcon(
                AssetConst.pin,
                size: 20,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(order.address, style: AppTextStyles.bodyMedium),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const PrimaryButton(
            label: 'Ayuda por WhatsApp',
            icon: AssetConst.chat,
            background: AppTheme.navy,
            foreground: Colors.white,
            onTap: ToastManager.whatsAppPending,
          ),
        ],
      ),
    );
  }
}
