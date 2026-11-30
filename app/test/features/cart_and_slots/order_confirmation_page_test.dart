import 'package:campuseats/features/cart_and_slots/domain/entities/cart_item.dart';
import 'package:campuseats/features/cart_and_slots/domain/entities/time_slot.dart';
import 'package:campuseats/features/cart_and_slots/presentation/bloc/cart_cubit.dart';
import 'package:campuseats/features/cart_and_slots/presentation/pages/order_confirmation_page.dart';
import 'package:campuseats/features/menu/domain/entities/dish.dart';
import 'package:campuseats/features/orders/domain/entities/order.dart';
import 'package:campuseats/features/orders/domain/repositories/orders_repository.dart';
import 'package:campuseats/features/orders/presentation/bloc/orders_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dish = Dish(
    id: 'dish-1',
    name: 'Poulet Yassa',
    description: 'Plat du jour',
    priceFcfa: 2500,
    imageUrl: '',
    day: 'Lundi',
  );
  const slot = TimeSlot(
    id: 'slot-1',
    label: '12h00-13h00',
    capacity: 30,
    reserved: 10,
  );

  testWidgets('shows the order error and keeps the cart when creation fails', (
    tester,
  ) async {
    final cartCubit = CartCubit()
      ..addDish(dish)
      ..selectSlot(slot);
    final ordersCubit = OrdersCubit(_FailingOrdersRepository());

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cartCubit),
          BlocProvider.value(value: ordersCubit),
        ],
        child: const MaterialApp(home: OrderConfirmationPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simuler le paiement et confirmer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Ce créneau est complet ou fermé.'), findsOneWidget);
    expect(cartCubit.state.items, hasLength(1));
    expect(cartCubit.state.selectedSlot?.id, slot.id);
  });
}

class _FailingOrdersRepository implements OrdersRepository {
  @override
  Future<List<Order>> getOrders() async => [];

  @override
  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
    required PaymentMethod paymentMethod,
  }) async {
    throw Exception('Ce créneau est complet ou fermé.');
  }

  @override
  Future<Order> cancelOrder(String orderId) =>
      Future.error(UnimplementedError());

  @override
  Future<Order> updateStatus(String orderId, OrderStatus status) =>
      Future.error(UnimplementedError());
}
