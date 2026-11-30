import '../../../../core/storage/token_storage.dart';
import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_datasource.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final OrdersRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  OrdersRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  @override
  Future<List<Order>> getOrders() async {
    final role = await tokenStorage.getRole();
    if (role == 'staff' || role == 'admin') {
      return remoteDataSource.getStaffOrders();
    }
    return remoteDataSource.getStudentOrders();
  }

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
    required PaymentMethod paymentMethod,
  }) {
    return remoteDataSource.placeOrder(
      items: items,
      slot: slot,
      totalFcfa: totalFcfa,
      paymentMethod: paymentMethod,
    );
  }

  @override
  Future<Order> cancelOrder(String orderId) {
    return remoteDataSource.cancelOrder(orderId);
  }

  @override
  Future<Order> updateStatus(String orderId, OrderStatus status) {
    return remoteDataSource.updateStatus(orderId, status);
  }
}
