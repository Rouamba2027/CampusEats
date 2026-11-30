import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../entities/order.dart';

abstract class OrdersRepository {
  Future<List<Order>> getOrders();
  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
    required PaymentMethod paymentMethod,
  });
  Future<Order> cancelOrder(String orderId);
  Future<Order> updateStatus(String orderId, OrderStatus status);
}
