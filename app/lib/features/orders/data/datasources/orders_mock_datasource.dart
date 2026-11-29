import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../../menu/domain/entities/dish.dart';
import '../../domain/entities/order.dart';

class OrdersMockDataSource {
  final List<Order> _orders = [
    Order(
      id: 'o1',
      number: '#CE2025-001',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      status: OrderStatus.pickedUp,
      items: const [
        CartItem(
          dish: Dish(
            id: 'd1',
            name: 'Poulet Yassa',
            description: '',
            priceFcfa: 2500,
            imageUrl: '',
            day: 'Lundi',
          ),
          quantity: 1,
        ),
      ],
      slot: const TimeSlot(
        id: 's1',
        label: '12h00-13h00',
        capacity: 30,
        reserved: 20,
      ),
      totalFcfa: 2500,
      customerName: 'Amina Diallo',
    ),
  ];

  int _counter = 2;

  Future<List<Order>> getOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<Order>.from(_orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final order = Order(
      id: 'o$_counter',
      number: '#CE2025-${_counter.toString().padLeft(3, '0')}',
      createdAt: DateTime.now(),
      status: OrderStatus.received,
      items: items,
      slot: slot,
      totalFcfa: totalFcfa,
      customerName: 'Amina Diallo',
    );
    _counter++;
    _orders.add(order);
    return order;
  }

  Future<Order> cancelOrder(String orderId) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    final updated = _orders[index].copyWith(status: OrderStatus.cancelled);
    _orders[index] = updated;
    return updated;
  }

  Future<Order> updateStatus(String orderId, OrderStatus status) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    final updated = _orders[index].copyWith(status: status);
    _orders[index] = updated;
    return updated;
  }
}
