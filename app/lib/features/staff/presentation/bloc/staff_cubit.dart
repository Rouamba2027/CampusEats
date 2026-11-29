import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/repositories/orders_repository.dart';

part 'staff_state.dart';

class StaffCubit extends Cubit<StaffState> {
  final OrdersRepository ordersRepository;

  StaffCubit(this.ordersRepository) : super(const StaffState());

  Future<void> load() async {
    emit(state.copyWith(status: StaffStatus.loading));
    try {
      final orders = await ordersRepository.getOrders();
      emit(state.copyWith(status: StaffStatus.success, orders: orders));
    } catch (_) {
      emit(
        state.copyWith(
          status: StaffStatus.error,
          error: 'Impossible de charger les commandes.',
        ),
      );
    }
  }

  void setSlotFilter(String? filter) {
    if (filter == null || filter == 'Tous') {
      emit(state.copyWith(clearSlotFilter: true));
    } else {
      emit(state.copyWith(slotFilter: filter));
    }
  }

  Future<void> updateStatus(String orderId, OrderStatus status) async {
    await ordersRepository.updateStatus(orderId, status);
    await load();
  }
}
