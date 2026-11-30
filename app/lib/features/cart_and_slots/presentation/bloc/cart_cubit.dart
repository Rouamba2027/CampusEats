import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../menu/domain/entities/dish.dart';
import '../../data/datasources/time_slot_remote_datasource.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/entities/time_slot.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final TimeSlotRemoteDataSource? timeSlotRemoteDataSource;

  CartCubit([this.timeSlotRemoteDataSource]) : super(const CartState());

  void addDish(Dish dish, {int quantity = 1}) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((i) => i.dish.id == dish.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(
        quantity: items[index].quantity + quantity,
      );
    } else {
      items.add(CartItem(dish: dish, quantity: quantity));
    }
    emit(state.copyWith(items: items));
  }

  void increment(String dishId) {
    final items = state.items
        .map(
          (i) => i.dish.id == dishId ? i.copyWith(quantity: i.quantity + 1) : i,
        )
        .toList();
    emit(state.copyWith(items: items));
  }

  void decrement(String dishId) {
    final items = <CartItem>[];
    for (final item in state.items) {
      if (item.dish.id == dishId) {
        if (item.quantity > 1) {
          items.add(item.copyWith(quantity: item.quantity - 1));
        }
      } else {
        items.add(item);
      }
    }
    emit(state.copyWith(items: items));
  }

  void remove(String dishId) {
    emit(
      state.copyWith(
        items: state.items.where((i) => i.dish.id != dishId).toList(),
      ),
    );
  }

  void clear() {
    emit(const CartState());
  }

  Future<void> loadSlots() async {
    emit(state.copyWith(loadingSlots: true, clearError: true));
    try {
      if (timeSlotRemoteDataSource != null) {
        final slots = await timeSlotRemoteDataSource!.getTimeSlots();
        emit(state.copyWith(slots: slots, loadingSlots: false));
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        const slots = [
          TimeSlot(id: 's1', label: '11h00-12h00', capacity: 30, reserved: 18),
          TimeSlot(id: 's2', label: '12h00-13h00', capacity: 30, reserved: 30),
          TimeSlot(id: 's3', label: '13h00-14h00', capacity: 30, reserved: 12),
          TimeSlot(id: 's4', label: '14h00-15h00', capacity: 30, reserved: 25),
        ];
        emit(state.copyWith(slots: slots, loadingSlots: false));
      }
    } catch (_) {
      emit(
        state.copyWith(
          loadingSlots: false,
          error: 'Impossible de charger les créneaux.',
        ),
      );
    }
  }

  void selectSlot(TimeSlot slot) {
    if (slot.isFull) return;
    emit(state.copyWith(selectedSlot: slot));
  }
}
