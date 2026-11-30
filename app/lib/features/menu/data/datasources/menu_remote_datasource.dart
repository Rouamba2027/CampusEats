import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/entities/dish.dart';
import '../../domain/entities/menu.dart';
import '../models/dish_model.dart';

class MenuRemoteDataSource {
  final DioClient dioClient;
  final Set<String> _favoriteDishIds = {};

  MenuRemoteDataSource({required this.dioClient});

  Dio get _dio => dioClient.dio;

  Future<void> _refreshFavoriteDishIds() async {
    final token = await dioClient.tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      _favoriteDishIds.clear();
      return;
    }
    try {
      final response = await _dio.get('/dishes/favorites');
      final favoriteIds = response.data['data'] as List<dynamic>;
      _favoriteDishIds
        ..clear()
        ..addAll(favoriteIds.map((id) => id.toString()));
    } on DioException {
      _favoriteDishIds.clear();
    }
  }

  static const List<String> _frenchDays = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  Future<List<Menu>> getWeeklyMenu() async {
    try {
      final response = await _dio.get('/menus');
      await _refreshFavoriteDishIds();
      final data = response.data['data'] as List<dynamic>;

      final now = DateTime.now();
      final todayName = _frenchDays[now.weekday - 1];

      final menus = <Menu>[];
      for (final item in data) {
        final map = item as Map<String, dynamic>;
        DateTime? menuDate;
        if (map['date'] != null) {
          menuDate = DateTime.tryParse(map['date'].toString());
        }

        String day = '';
        if (menuDate != null) {
          day = _frenchDays[menuDate.weekday - 1];
        } else {
          final title = map['title'] as String? ?? '';
          day = _frenchDays.firstWhere(
            (d) => title.toLowerCase().contains(d.toLowerCase()),
            orElse: () => 'Lundi',
          );
        }

        final isToday = day == todayName;

        final rawDishes = map['dishes'] as List<dynamic>? ?? [];
        final dishes = rawDishes.map((d) {
          final dishMap = Map<String, dynamic>.from(d as Map<String, dynamic>);
          dishMap['day'] = day;
          final dishId = (dishMap['id'] ?? dishMap['_id'] ?? '').toString();
          dishMap['isFavorite'] = _favoriteDishIds.contains(dishId);
          return DishModel.fromJson(dishMap);
        }).toList();

        menus.add(Menu(day: day, dishes: dishes, isToday: isToday));
      }

      // Sort by weekday order
      menus.sort((a, b) {
        final indexA = _frenchDays.indexOf(a.day);
        final indexB = _frenchDays.indexOf(b.day);
        return indexA.compareTo(indexB);
      });

      return menus;
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur lors du chargement des menus',
      );
    }
  }

  Future<Dish> getDishById(String id) async {
    try {
      await _refreshFavoriteDishIds();
      return await _getDishById(id);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur lors du chargement du plat',
      );
    }
  }

  Future<Dish> _getDishById(String id) async {
    final response = await _dio.get('/dishes');
    final list = response.data['data'] as List<dynamic>;
    final match = list.firstWhere(
      (dish) => (dish['_id'] == id || dish['id'] == id),
      orElse: () => throw Exception('Plat introuvable'),
    ) as Map<String, dynamic>;

    final dishMap = Map<String, dynamic>.from(match);
    dishMap['isFavorite'] = _favoriteDishIds.contains(id);
    return DishModel.fromJson(dishMap);
  }

  Future<Dish> toggleFavorite(String dishId) async {
    try {
      await _refreshFavoriteDishIds();
      if (_favoriteDishIds.contains(dishId)) {
        await _dio.delete('/dishes/$dishId/favorite');
        _favoriteDishIds.remove(dishId);
      } else {
        await _dio.put('/dishes/$dishId/favorite');
        _favoriteDishIds.add(dishId);
      }
      return await _getDishById(dishId);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors de la mise à jour des favoris',
      );
    }
  }
}
