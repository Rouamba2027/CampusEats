import '../../domain/entities/dish.dart';
import '../../domain/entities/menu.dart';
import '../../domain/repositories/menu_repository.dart';
import '../datasources/menu_mock_datasource.dart';

class MenuRepositoryImpl implements MenuRepository {
  final MenuMockDataSource dataSource;

  MenuRepositoryImpl(this.dataSource);

  @override
  Future<List<Menu>> getWeeklyMenu() => dataSource.getWeeklyMenu();

  @override
  Future<Dish> getDishById(String id) => dataSource.getDishById(id);

  @override
  Future<Dish> toggleFavorite(String dishId) => dataSource.toggleFavorite(dishId);
}
