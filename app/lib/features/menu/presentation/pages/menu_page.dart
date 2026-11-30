import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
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
        title: const Text('Menu du jour'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, cart) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton(
                  onPressed: () => context.push('/cart'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: Text('Panier · ${cart.count}'),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => context.read<AuthCubit>().logout(),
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
                    height: 56,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                          onSelected: (_) => context.read<MenuCubit>().selectDay(index),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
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
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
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
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  dish.imageUrl,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 96,
                    height: 96,
                    color: AppColors.backgroundAlt,
                    child: const Icon(Icons.restaurant, color: AppColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dish.name, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            dish.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            CurrencyFormatter.formatFcfa(dish.priceFcfa),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          SizedBox(
                            height: 40,
                            child: OutlinedButton(
                              onPressed: dish.isAvailable
                                  ? () {
                                      context.read<CartCubit>().addDish(dish);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('${dish.name} ajouté au panier')),
                                      );
                                    }
                                  : null,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.primarySoft,
                                foregroundColor: AppColors.primaryDark,
                                side: const BorderSide(color: AppColors.primary),
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text('Ajouter'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
