import '../../domain/entities/dish.dart';
import '../../domain/entities/menu.dart';
import '../../domain/repositories/menu_repository.dart';
import '../datasources/menu_remote_datasource.dart';

class MenuRepositoryImpl implements MenuRepository {
  final MenuRemoteDataSource remoteDataSource;

  MenuRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Menu>> getWeeklyMenu() => remoteDataSource.getWeeklyMenu();

  @override
  Future<Dish> getDishById(String id) => remoteDataSource.getDishById(id);

  @override
  Future<Dish> toggleFavorite(String dishId) =>
      remoteDataSource.toggleFavorite(dishId);
}
