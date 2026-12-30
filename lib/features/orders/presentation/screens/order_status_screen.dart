import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/app_icon.dart';
import 'package:bluequito_andina_app/core/common/cover_photo.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/loading_shape.dart';
import 'package:bluequito_andina_app/core/common/primary_button.dart';
import 'package:bluequito_andina_app/core/common/round_icon_button.dart';
import 'package:bluequito_andina_app/core/common/status_message.dart';
import 'package:bluequito_andina_app/core/constants/asset_const.dart';
import 'package:bluequito_andina_app/core/models/api_exception.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/core/themes/app_themes.dart';
import 'package:bluequito_andina_app/core/utils/formatters.dart';
import 'package:bluequito_andina_app/core/utils/toast_manager.dart';
import 'package:bluequito_andina_app/features/nav_bar/presentation/screens/bottom_nav_bar.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/orders/presentation/providers/orders_provider.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_card.dart';
import 'package:bluequito_andina_app/features/orders/presentation/widgets/order_trail.dart';
import 'package:bluequito_andina_app/features/settings/presentation/open_whatsapp.dart';

/// Screen 8. Order confirmation and status.
class OrderStatusScreen extends ConsumerWidget {
  const OrderStatusScreen({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The list behind shows the same status
    ref.listen(orderProvider(number), (_, next) {
      if (next.value case final order?) {
        ref.read(ordersProvider.notifier).update(order);
      }
    });
    final state = ref.watch(orderProvider(number));
    final order =
        state.value ??
        // What the list already knew, shown until the order is loaded
        ref
            .read(ordersProvider)
            .value
            ?.where((order) => '${order.number}' == number)
            .firstOrNull;
    if (order != null) {
      return _OrderView(order: order, onRefresh: () => _refresh(ref));
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(title: 'Pedido'),
            Expanded(
              child: switch (state.isLoading ? null : state.error) {
                null => ListView(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                  children: const [
                    LoadingShape(height: 260),
                    SizedBox(height: 22),
                    LoadingShape(height: 120),
                  ],
                ),
                ApiException(code: 'NOT_FOUND') => StatusMessage(
                  title: 'No encontramos este pedido',
                  message: 'Mira todos tus pedidos en la lista.',
                  actionLabel: 'Ver mis pedidos',
                  onAction: () => context.go(Routes.orders),
                ),
                final error => StatusMessage.error(
                  error,
                  onRetry: () => ref.invalidate(orderProvider(number)),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    try {
      ref.invalidate(orderProvider(number));
      await ref.read(orderProvider(number).future);
    } on ApiException catch (error) {
      ToastManager.show(error.message);
    }
  }
}

class _OrderView extends StatelessWidget {
  const _OrderView({required this.order, required this.onRefresh});

  final Order order;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final cancelledOn = order.cancelledOn;

    return Scaffold(
      body: RefreshIndicator(
        color: AppTheme.navy,
        backgroundColor: Colors.white,
        edgeOffset: MediaQuery.paddingOf(context).top,
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          child: ColoredBox(
            color: AppTheme.navy,
            child: Column(
              children: [
                Stack(
                  children: [
                    if (cancelledOn == null)
                      OrderTrail(order: order)
                    else
                      CoverPhoto(curve: CoverHeader.curveOf(context)),
                    Positioned(
                      left: 18,
                      top: MediaQuery.paddingOf(context).top + 6,
                      child: RoundIconButton(
                        icon: AssetConst.back,
                        label: 'Volver',
                        background: Colors.white,
                        onTap: () => goBack(context),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 26),
                  child: Column(
                    children: [
                      Text(
                        cancelledOn == null
                            ? order.status.message
                            : 'Tu pedido fue cancelado',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.headline.copyWith(
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        cancelledOn == null
                            ? 'Pedido #${order.number} confirmado'
                            : 'Pedido #${order.number}, '
                                  '${Formatters.date(cancelledOn)}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      if (order.cancelReason case final reason?)
                        _CancelReason(reason),
                    ],
                  ),
                ),
                _OrderSummary(order: order),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CancelReason extends StatelessWidget {
  const _CancelReason(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: AppTheme.onNavySoft,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Motivo',
            style: AppTextStyles.bodySmall.copyWith(color: AppTheme.gold),
          ),
          const SizedBox(height: 2),
          Text(
            reason,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _OrderSummary extends ConsumerWidget {
  const _OrderSummary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        22,
        20,
        BottomNavBar.spaceBelow(context),
      ),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.sheetRadius),
        ),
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
                  Text(
                    order.isCancelled ? 'Total' : 'Pagado',
                    style: AppTextStyles.bodySmall,
                  ),
                  Text(
                    Formatters.price(order.total),
                    style: AppTextStyles.labelLarge.copyWith(fontSize: 19),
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
          PrimaryButton(
            label: 'Ayuda por WhatsApp',
            icon: AssetConst.chat,
            background: AppTheme.navy,
            foreground: Colors.white,
            onTap: () => openWhatsApp(
              context,
              ref,
              message: 'Hola, tengo una pregunta sobre mi pedido #${order.number}.',
            ),
          ),
        ],
      ),
    );
  }
}
