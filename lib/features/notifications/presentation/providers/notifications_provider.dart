import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/notifications/model/app_notification.dart';

// TODO(api): sample messages, newest first. Replace with the customer's own
// notifications from the backend.
final notificationsProvider = Provider<List<AppNotification>>(
  (ref) => ref.watch(isGuestProvider) ? const [] : _sampleNotifications,
);

final _sampleNotifications = [
  AppNotification.order(
    title: 'Tu pedido va en camino',
    body: 'Pedido #1042',
    date: DateTime(2026, 12, 24),
    orderId: '1042',
  ),
  AppNotification.offer(
    title: 'Oferta en Corazón Saludable',
    body: '20% menos',
    date: DateTime(2026, 12, 23),
    productId: 'corazon-saludable',
  ),
  AppNotification.order(
    title: 'Preparamos tu pedido',
    body: 'Pedido #1042',
    date: DateTime(2026, 12, 23),
    orderId: '1042',
  ),
  AppNotification.order(
    title: 'Recibimos tu pedido',
    body: 'Pedido #1042',
    date: DateTime(2026, 12, 22),
    orderId: '1042',
  ),
  AppNotification.order(
    title: 'Tu pedido fue entregado',
    body: 'Pedido #1027',
    date: DateTime(2026, 12, 6),
    orderId: '1027',
  ),
  AppNotification.order(
    title: 'Cancelamos tu pedido',
    body: 'Pedido #1020',
    date: DateTime(2026, 11, 27),
    orderId: '1020',
  ),
];
