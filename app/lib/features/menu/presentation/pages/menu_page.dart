import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
  @override
  void initState() {
    super.initState();
    context.read<MenuCubit>().loadWeeklyMenu();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu de la semaine'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.push('/cart'),
          ),
        ],
      ),
      body: BlocBuilder<MenuCubit, MenuState>(
        builder: (context, state) {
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
              return Column(
                children: [
                  SizedBox(
                    height: 52,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.menus.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final menu = state.menus[index];
                        final selected = index == state.selectedDayIndex;
                        return ChoiceChip(
                          label: Text(
                            menu.isToday
                                ? '${menu.day} (Aujourd\'hui)'
                                : menu.day,
                          ),
                          selected: selected,
                          onSelected: (_) =>
                              context.read<MenuCubit>().selectDay(index),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: selectedMenu.dishes.isEmpty
                        ? const EmptyView(
                            icon: Icons.no_meals_outlined,
                            title: 'Aucun plat disponible',
                            subtitle: 'Aucun plat prévu pour ce jour.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: selectedMenu.dishes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final dish = selectedMenu.dishes[index];
                              return _DishCard(dish: dish);
                            },
                          ),
                  ),
                ],
              );
          }
        },
      ),
    );
  }
}

class _DishCard extends StatelessWidget {
  final Dish dish;

  const _DishCard({required this.dish});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/menu/dish/${dish.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  dish.imageUrl,
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 88,
                    height: 88,
                    color: Colors.grey[200],
                    child: const Icon(Icons.restaurant),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dish.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.formatFcfa(dish.priceFcfa),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.add_shopping_cart),
                onPressed: dish.isAvailable
                    ? () {
                        context.read<CartCubit>().addDish(dish);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${dish.name} ajouté au panier'),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
