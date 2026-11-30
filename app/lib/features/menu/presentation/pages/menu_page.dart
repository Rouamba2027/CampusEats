import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../cart_and_slots/presentation/bloc/cart_cubit.dart';
import '../../domain/entities/dish.dart';
import '../bloc/menu_cubit.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _category = 'Tous';
  static const _categories = ['Tous', 'Plats', 'Entrées', 'Desserts'];

  @override
  void initState() {
    super.initState();
    final cubit = context.read<MenuCubit>();
    if (cubit.state.status == MenuStatus.initial) {
      cubit.loadWeeklyMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<MenuCubit, MenuState>(
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Menu du jour',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      BlocBuilder<CartCubit, CartState>(
                        builder: (context, cart) => InkWell(
                          onTap: () => context.push('/cart'),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Panier · ${cart.count}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.status == MenuStatus.success &&
                    state.menus.length > 1)
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.menus.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final menu = state.menus[index];
                        final selected = index == state.selectedDayIndex;
                        return ChoiceChip(
                          label: Text(menu.isToday
                              ? '${menu.day} (Aujourd\'hui)'
                              : menu.day),
                          selected: selected,
                          onSelected: (_) =>
                              context.read<MenuCubit>().selectDay(index),
                        );
                      },
                    ),
                  ),
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final c = _categories[i];
                      final selected = c == _category;
                      return ChoiceChip(
                        label: Text(c),
                        selected: selected,
                        onSelected: (_) => setState(() => _category = c),
                      );
                    },
                  ),
                ),
                Expanded(child: _buildBody(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(MenuState state) {
    switch (state.status) {
      case MenuStatus.initial:
      case MenuStatus.loading:
        return const LoadingView(message: 'Chargement du menu...');
      case MenuStatus.error:
        return ErrorView(
          message: state.errorMessage ?? 'Erreur',
          onRetry: () => context.read<MenuCubit>().loadWeeklyMenu(),
        );
      case MenuStatus.empty:
        return EmptyView(
          icon: Icons.restaurant_menu,
          title: 'Aucun plat disponible',
          subtitle: 'Revenez plus tard pour découvrir le menu.',
          actionLabel: 'Actualiser',
          onAction: () => context.read<MenuCubit>().loadWeeklyMenu(),
        );
      case MenuStatus.success:
        final selectedMenu = state.menus[state.selectedDayIndex];
        final dishes = selectedMenu.dishes.where((d) {
          if (_category == 'Tous') return true;
          return _categoryFor(d) == _category;
        }).toList();
        if (dishes.isEmpty) {
          return const EmptyView(
            icon: Icons.no_meals_outlined,
            title: 'Aucun plat dans cette catégorie',
            subtitle: 'Essayez une autre catégorie.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          itemCount: dishes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _DishCard(dish: dishes[index]),
        );
    }
  }

  String _categoryFor(Dish d) {
    final name = d.name.toLowerCase();
    if (name.contains('salade') ||
        name.contains('soupe') ||
        name.contains('accras') ||
        name.contains('entrée')) {
      return 'Entrées';
    }
    if (name.contains('mangue') ||
        name.contains('bissap') ||
        name.contains('dessert') ||
        name.contains('fruit') ||
        name.contains('jus')) {
      return 'Desserts';
    }
    return 'Plats';
  }
}

class _DishCard extends StatelessWidget {
  final Dish dish;
  const _DishCard({required this.dish});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('/menu/dish/${dish.id}'),
            borderRadius: BorderRadius.circular(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 96,
                height: 96,
                child: dish.imageUrl.isNotEmpty
                    ? Image.network(
                        dish.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _fallback(),
                      )
                    : _fallback(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => context.push('/menu/dish/${dish.id}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      dish.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                ),
                Text(
                  dish.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      CurrencyFormatter.formatFcfa(dish.priceFcfa),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextButton(
                      onPressed: () => context.push('/menu/dish/${dish.id}'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 36),
                      ),
                      child: const Text('Détails'),
                    ),
                    SizedBox(
                      height: 40,
                      child: OutlinedButton(
                        onPressed: dish.isAvailable
                            ? () {
                                context.read<CartCubit>().addDish(dish);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          '${dish.name} ajouté au panier')),
                                );
                              }
                            : null,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.primarySoft,
                          foregroundColor: AppColors.primaryDark,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 40),
                        ),
                        child: const Text('Ajouter'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant, color: AppColors.primaryDark),
    );
  }
}
