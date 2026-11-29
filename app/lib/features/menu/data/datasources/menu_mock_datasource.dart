import '../../domain/entities/dish.dart';
import '../../domain/entities/menu.dart';

class MenuMockDataSource {
  final List<Dish> _dishes = [
    const Dish(
      id: 'd1',
      name: 'Poulet Yassa',
      description: 'Poulet mariné au citron et aux oignons, servi avec du riz.',
      priceFcfa: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=800',
      day: 'Lundi',
    ),
    const Dish(
      id: 'd2',
      name: 'Riz sauce arachide',
      description: 'Riz blanc accompagné d\'une sauce arachide onctueuse.',
      priceFcfa: 2000,
      imageUrl:
          'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=800',
      day: 'Lundi',
    ),
    const Dish(
      id: 'd3',
      name: 'Attiéké poisson',
      description: 'Attiéké frais avec poisson braisé et légumes.',
      priceFcfa: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=800',
      day: 'Mardi',
    ),
    const Dish(
      id: 'd4',
      name: 'Pâtes bolognaise',
      description: 'Pâtes al dente avec sauce tomate et viande hachée.',
      priceFcfa: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800',
      day: 'Mardi',
    ),
    const Dish(
      id: 'd5',
      name: 'Thiéboudienne',
      description: 'Riz au poisson, légumes et sauce tomate traditionnelle.',
      priceFcfa: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1633945274405-b6c8069047b0?w=800',
      day: 'Mercredi',
    ),
    const Dish(
      id: 'd6',
      name: 'Salade César',
      description: 'Salade croquante, poulet grillé, parmesan et croûtons.',
      priceFcfa: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1550304943-4f24f54ddde9?w=800',
      day: 'Mercredi',
    ),
    const Dish(
      id: 'd7',
      name: 'Mafé bœuf',
      description: 'Bœuf tendre dans une sauce arachide, servi avec du riz.',
      priceFcfa: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=800',
      day: 'Jeudi',
    ),
    const Dish(
      id: 'd8',
      name: 'Omelette garnie',
      description: 'Omelette aux légumes frais, servie avec frites.',
      priceFcfa: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1510693206972-df098062cb71?w=800',
      day: 'Jeudi',
    ),
    const Dish(
      id: 'd9',
      name: 'Poisson braisé',
      description: 'Poisson braisé aux épices, accompagnement au choix.',
      priceFcfa: 2500,
      imageUrl:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=800',
      day: 'Vendredi',
    ),
    const Dish(
      id: 'd10',
      name: 'Couscous légumes',
      description: 'Couscous léger avec légumes de saison.',
      priceFcfa: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1582576163090-09d3b6f8a969?w=800',
      day: 'Vendredi',
    ),
  ];

  static const _days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];

  Future<List<Menu>> getWeeklyMenu() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final todayIndex = DateTime.now().weekday - 1;
    final todayName = todayIndex >= 0 && todayIndex < _days.length
        ? _days[todayIndex]
        : 'Lundi';
    return _days.map((day) {
      final dishes = _dishes.where((d) => d.day == day).toList();
      return Menu(day: day, dishes: dishes, isToday: day == todayName);
    }).toList();
  }

  Future<Dish> getDishById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _dishes.firstWhere((d) => d.id == id);
  }

  Future<Dish> toggleFavorite(String dishId) async {
    final index = _dishes.indexWhere((d) => d.id == dishId);
    final updated = _dishes[index].copyWith(
      isFavorite: !_dishes[index].isFavorite,
    );
    _dishes[index] = updated;
    return updated;
  }
}
