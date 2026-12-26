import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/router/routes.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/widgets/notification_card.dart';

/// Order updates and offers. Opened from the bell on Home.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _open(BuildContext context, AppNotification notification) {
    final orderId = notification.orderId;
    final productId = notification.productId;
    if (orderId != null) {
      context.go(Routes.orderStatus(orderId));
    } else if (productId != null) {
      context.push(Routes.productDetail(productId));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const CustomAppBar(title: 'Notificaciones'),
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Text(
                        'No tienes avisos nuevos',
                        style: AppTextStyles.bodyLarge,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        6,
                        14,
                        MediaQuery.paddingOf(context).bottom + 16,
                      ),
                      children: [
                        for (final notification in notifications)
                          NotificationCard(
                            notification: notification,
                            onTap: () => _open(context, notification),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
