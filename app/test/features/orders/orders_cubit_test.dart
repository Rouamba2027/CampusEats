import 'package:bloc_test/bloc_test.dart';
import 'package:campuseats/features/cart_and_slots/domain/entities/time_slot.dart';
import 'package:campuseats/features/orders/domain/entities/order.dart';
import 'package:campuseats/features/orders/domain/repositories/orders_repository.dart';
import 'package:campuseats/features/orders/presentation/bloc/orders_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

void main() {
  late MockOrdersRepository repository;
  final order = Order(
    id: 'o1',
    number: '#CE-0001',
    createdAt: DateTime(2026, 1, 1),
    status: OrderStatus.received,
    items: const [],
    slot: const TimeSlot(
        id: 's1', label: '12h00-13h00', capacity: 30, reserved: 0),
    totalFcfa: 2500,
    customerName: 'Amina',
  );

  setUp(() {
    repository = MockOrdersRepository();
  });

  blocTest<OrdersCubit, OrdersState>(
    'loadOrders emits loading then success',
    build: () {
      when(() => repository.getOrders()).thenAnswer((_) async => [order]);
      return OrdersCubit(repository);
    },
    act: (cubit) => cubit.loadOrders(),
    expect: () => [
      isA<OrdersState>()
          .having((s) => s.status, 'status', OrdersViewStatus.loading),
      isA<OrdersState>()
          .having((s) => s.status, 'status', OrdersViewStatus.success)
          .having((s) => s.orders.length, 'orders', 1),
    ],
  );

  blocTest<OrdersCubit, OrdersState>(
    'loadOrders emits loading then error on failure',
    build: () {
      when(() => repository.getOrders()).thenThrow(Exception('boom'));
      return OrdersCubit(repository);
    },
    act: (cubit) => cubit.loadOrders(),
    expect: () => [
      isA<OrdersState>()
          .having((s) => s.status, 'status', OrdersViewStatus.loading),
      isA<OrdersState>()
          .having((s) => s.status, 'status', OrdersViewStatus.error),
    ],
  );
}
