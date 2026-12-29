import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:bluequito_andina_app/features/auth/controller/auth_provider.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';

CartItem _item(String id, int quantity) => CartItem(
  product: dummyProducts.firstWhere((p) => p.id == id),
  quantity: quantity,
);

const _sampleAddress = 'Av. Ejemplo 123, Quito, Pichincha';
const _sampleDelivery = 3.5;

// TODO(api): sample orders. Replace with the customer's orders.
List<Order> _sampleOrders() => [
  Order(
    id: '1042',
    statusDates: [
      DateTime(2026, 12, 22),
      DateTime(2026, 12, 23),
      DateTime(2026, 12, 24),
    ],
    status: OrderStatus.onTheWay,
    address: _sampleAddress,
    deliveryCost: _sampleDelivery,
    items: [
      _item('estres-ansiedad', 1),
      _item('set-cebolla-biotina', 1),
      _item('cafe-molido', 1),
    ],
  ),
  Order(
    id: '1027',
    statusDates: [
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 4),
      DateTime(2026, 12, 5),
      DateTime(2026, 12, 6),
    ],
    status: OrderStatus.delivered,
    address: _sampleAddress,
    deliveryCost: _sampleDelivery,
    items: [_item('ligamentos-fuertes', 1), _item('prosta-sana', 1)],
  ),
  Order(
    id: '1020',
    statusDates: [DateTime(2026, 11, 26)],
    status: OrderStatus.received,
    cancelledOn: DateTime(2026, 11, 27),
    cancelReason: 'Cancelamos el pedido como nos pediste por WhatsApp.',
    address: _sampleAddress,
    deliveryCost: _sampleDelivery,
    items: [_item('triple-magnesio', 1)],
  ),
  Order(
    id: '1015',
    statusDates: [
      DateTime(2026, 11, 18),
      DateTime(2026, 11, 19),
      DateTime(2026, 11, 20),
      DateTime(2026, 11, 21),
    ],
    status: OrderStatus.delivered,
    address: _sampleAddress,
    deliveryCost: _sampleDelivery,
    items: [_item('diabetes', 1)],
  ),
];

// TODO(api): the orders just paid, until the real ones come from the backend.
final paidOrdersProvider = StateProvider<List<Order>>((ref) {
  ref.watch(authProvider.select((user) => user?.id));
  return const [];
});

final ordersProvider = Provider<List<Order>>(
  (ref) => [...ref.watch(paidOrdersProvider), ..._sampleOrders()],
);

final orderProvider = Provider.family<Order?, String>(
  (ref, id) => ref.watch(ordersProvider).where((o) => o.id == id).firstOrNull,
);
