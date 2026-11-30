import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository repository;

  OrdersCubit(this.repository) : super(const OrdersState());

  Future<void> loadOrders() async {
    emit(state.copyWith(status: OrdersViewStatus.loading));
    try {
      final orders = await repository.getOrders();
      emit(
        state.copyWith(
          status: orders.isEmpty
              ? OrdersViewStatus.empty
              : OrdersViewStatus.success,
          orders: orders,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OrdersViewStatus.error,
          error: 'Impossible de charger les commandes.',
        ),
      );
    }
  }

  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
    required PaymentMethod paymentMethod,
  }) async {
    final order = await repository.placeOrder(
      items: items,
      slot: slot,
      totalFcfa: totalFcfa,
      paymentMethod: paymentMethod,
    );
    await loadOrders();
    return order;
  }

  Future<void> cancelOrder(String orderId) async {
    await repository.cancelOrder(orderId);
    await loadOrders();
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await repository.updateStatus(orderId, status);
    await loadOrders();
  }

  void setFilter(String filter) {
    emit(state.copyWith(filter: filter));
  }
}
