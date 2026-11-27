import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_mock_datasource.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersMockDataSource dataSource;

  OrdersRepositoryImpl(this.dataSource);

  @override
  Future<List<Order>> getOrders() => dataSource.getOrders();

  @override
  Future<Order> placeOrder({required List<CartItem> items, required TimeSlot slot, required int totalFcfa}) {
    return dataSource.placeOrder(items: items, slot: slot, totalFcfa: totalFcfa);
  }

  @override
  Future<Order> cancelOrder(String orderId) => dataSource.cancelOrder(orderId);

  @override
  Future<Order> updateStatus(String orderId, OrderStatus status) => dataSource.updateStatus(orderId, status);
}
