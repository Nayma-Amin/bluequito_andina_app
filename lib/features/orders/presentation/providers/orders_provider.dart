import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bluequito_andina_app/features/cart/model/cart_item.dart';
import 'package:bluequito_andina_app/features/orders/model/order.dart';
import 'package:bluequito_andina_app/features/products/model/dummy_products.dart';

CartItem _item(String id, int quantity) => CartItem(
  product: dummyProducts.firstWhere((p) => p.id == id),
  quantity: quantity,
);

const _sampleAddress = 'Av. Ejemplo 123, Quito, Pichincha';

// TODO(api): sample orders. Replace with the customer's orders.
List<Order> _sampleOrders() => [
  Order(
    id: '1042',
    date: DateTime(2026, 12, 22),
    status: OrderStatus.onTheWay,
    address: _sampleAddress,
    items: [
      _item('moringa-complex', 1),
      _item('super-energia', 1),
      _item('cafe-molido', 2),
    ],
  ),
  Order(
    id: '1027',
    date: DateTime(2026, 12, 3),
    status: OrderStatus.delivered,
    address: _sampleAddress,
    items: [_item('cafe-molido', 1), _item('enzimas-digestivas', 1)],
  ),
  Order(
    id: '1015',
    date: DateTime(2026, 11, 18),
    status: OrderStatus.delivered,
    address: _sampleAddress,
    items: [_item('sin-stress', 1)],
  ),
];

final ordersProvider = Provider<List<Order>>((ref) => _sampleOrders());

final orderProvider = Provider.family<Order?, String>(
  (ref, id) => ref.watch(ordersProvider).where((o) => o.id == id).firstOrNull,
);
