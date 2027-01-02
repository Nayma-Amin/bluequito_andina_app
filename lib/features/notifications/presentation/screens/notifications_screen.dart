import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bluequito_andina_app/core/common/custom_app_bar.dart';
import 'package:bluequito_andina_app/core/common/paged_list.dart';
import 'package:bluequito_andina_app/core/common/refresh_on_return.dart';
import 'package:bluequito_andina_app/core/themes/app_style.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:bluequito_andina_app/features/notifications/presentation/widgets/notification_card.dart';

/// Order updates and offers. Opened from the bell on Home.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(notificationsProvider.notifier).refresh();
  }

  void _open(AppNotification notification) {
    // A product opens over the list, so the back button returns here
    if (notification.productId != null) {
      context.push(notification.route);
    } else {
      context.go(notification.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const NavyAppBar(title: 'Notificaciones'),
          Expanded(
            child: RefreshOnReturn(
              onReturn: ref.read(notificationsProvider.notifier).refresh,
              child: PagedList(
                state: ref.watch(notificationsProvider),
                notifier: ref.watch(notificationsProvider.notifier),
                padding: EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  MediaQuery.paddingOf(context).bottom + 16,
                ),
                loadingHeight: 80,
                empty: Center(
                  child: Text(
                    'No tienes avisos nuevos',
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
                itemBuilder: (notification) => NotificationCard(
                  notification: notification,
                  onTap: () => _open(notification),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
