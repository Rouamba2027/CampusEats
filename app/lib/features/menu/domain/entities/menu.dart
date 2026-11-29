import 'package:equatable/equatable.dart';

import 'dish.dart';

class Menu extends Equatable {
  final String day;
  final List<Dish> dishes;
  final bool isToday;

  const Menu({
    required this.day,
    required this.dishes,
    this.isToday = false,
  });

  @override
  List<Object?> get props => [day, dishes, isToday];
}
