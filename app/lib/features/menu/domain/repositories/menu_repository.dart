import '../entities/dish.dart';
import '../entities/menu.dart';

abstract class MenuRepository {
  Future<List<Menu>> getWeeklyMenu();
  Future<Dish> getDishById(String id);
  Future<Dish> toggleFavorite(String dishId);
}
