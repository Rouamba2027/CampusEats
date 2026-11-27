import 'package:equatable/equatable.dart';

import '../../../menu/domain/entities/dish.dart';

class CartItem extends Equatable {
  final Dish dish;
  final int quantity;

  const CartItem({required this.dish, required this.quantity});

  int get lineTotal => dish.priceFcfa * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(dish: dish, quantity: quantity ?? this.quantity);
  }

  @override
  List<Object?> get props => [dish, quantity];
}
