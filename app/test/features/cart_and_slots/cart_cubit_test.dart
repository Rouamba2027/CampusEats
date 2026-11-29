import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/features/cart_and_slots/domain/entities/cart_item.dart';
import 'package:campuseats/features/cart_and_slots/presentation/bloc/cart_cubit.dart';
import 'package:campuseats/features/menu/domain/entities/dish.dart';

void main() {
  const dish = Dish(
    id: 'd1',
    name: 'Poulet Yassa',
    description: 'desc',
    priceFcfa: 2500,
    imageUrl: '',
    day: 'Lundi',
  );

  group('CartCubit', () {
    blocTest<CartCubit, CartState>(
      'adds a dish to cart',
      build: CartCubit.new,
      act: (cubit) => cubit.addDish(dish),
      verify: (cubit) {
        expect(cubit.state.items.length, 1);
        expect(cubit.state.items.first.quantity, 1);
        expect(cubit.state.total, 2500);
      },
    );

    blocTest<CartCubit, CartState>(
      'increments quantity for existing dish',
      build: CartCubit.new,
      seed: () => const CartState(items: [CartItem(dish: dish, quantity: 1)]),
      act: (cubit) => cubit.addDish(dish),
      verify: (cubit) {
        expect(cubit.state.items.first.quantity, 2);
        expect(cubit.state.total, 5000);
      },
    );
  });
}
