import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../cart_and_slots/presentation/bloc/cart_cubit.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/bloc/orders_cubit.dart';
import '../../domain/entities/dish.dart';
import '../bloc/menu_cubit.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    final menuCubit = context.read<MenuCubit>();
    if (menuCubit.state.status == MenuStatus.initial) {
      menuCubit.loadWeeklyMenu();
    }
    final ordersCubit = context.read<OrdersCubit>();
    if (ordersCubit.state.status == OrdersViewStatus.initial) {
      ordersCubit.loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final fullName = user?.fullName.trim() ?? '';
    final firstName =
        fullName.isNotEmpty ? fullName.split(RegExp(r'\s+')).first : 'Étudiant';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final menuCubit = context.read<MenuCubit>();
            final ordersCubit = context.read<OrdersCubit>();
            await menuCubit.loadWeeklyMenu();
            await ordersCubit.loadOrders();
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.restaurant_menu,
                          color: AppColors.primaryDark, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'CampusEats',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      _IconCircle(
                        icon: Icons.notifications_none,
                        onTap: () => context.push('/notifications'),
                      ),
                      const SizedBox(width: 8),
                      BlocBuilder<CartCubit, CartState>(
                        builder: (context, cart) {
                          return InkWell(
                            onTap: () => context.push('/cart'),
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              height: 44,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Panier · ${cart.count}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour $firstName',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<OrdersCubit, OrdersState>(
                        builder: (context, state) {
                          final active = state.orders
                              .where((o) =>
                                  o.status == OrderStatus.received ||
                                  o.status == OrderStatus.preparing ||
                                  o.status == OrderStatus.ready)
                              .toList();
                          if (active.isEmpty) return const SizedBox.shrink();
                          final order = active.first;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ActiveOrderCard(order: order),
                              const SizedBox(height: 6),
                              TextButton(
                                onPressed: () => context.go('/orders'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 36),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Voir toutes mes commandes'),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
              BlocBuilder<MenuCubit, MenuState>(
                builder: (context, state) {
                  if (state.status == MenuStatus.loading) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }
                  if (state.status == MenuStatus.error) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child:
                            Text(state.errorMessage ?? 'Erreur de chargement'),
                      ),
                    );
                  }
                  final dishes =
                      _allDishes(state.menus.expand((m) => m.dishes).toList());
                  final categories = _groupByCategory(dishes);
                  if (categories.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Aucun plat disponible pour le moment.'),
                      ),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = categories[index];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 0, 8),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Row(
                                  children: [
                                    Text(
                                      entry.key,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const Spacer(),
                                    TextButton(
                                      onPressed: () => context.go('/menu'),
                                      child: const Text('Voir tout'),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 190,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.only(right: 20),
                                  itemCount: entry.value.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 12),
                                  itemBuilder: (context, i) =>
                                      _DishCard(dish: entry.value[i]),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: categories.length,
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
            ],
          ),
        ),
      ),
    );
  }

  List<Dish> _allDishes(List<Dish> dishes) {
    final seen = <String>{};
    final out = <Dish>[];
    for (final d in dishes) {
      if (seen.add(d.id)) out.add(d);
    }
    return out;
  }

  List<MapEntry<String, List<Dish>>> _groupByCategory(List<Dish> dishes) {
    final map = <String, List<Dish>>{};
    for (final d in dishes) {
      final key = _categoryFor(d);
      map.putIfAbsent(key, () => []).add(d);
    }
    const order = ['Entrées', 'Plats', 'Desserts', 'Boissons'];
    final entries = map.entries.toList();
    entries.sort((a, b) {
      final ia = order.indexOf(a.key);
      final ib = order.indexOf(b.key);
      return (ia == -1 ? 99 : ia).compareTo(ib == -1 ? 99 : ib);
    });
    return entries;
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

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconCircle({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textPrimary),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  final Order order;
  const _ActiveOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/orders/${order.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ma commande #${order.number}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Retrait ${order.slot.label}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                order.status.label,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DishCard extends StatelessWidget {
  final Dish dish;
  const _DishCard({required this.dish});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/menu/dish/${dish.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 148,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: dish.imageUrl.isNotEmpty
                  ? Image.network(
                      dish.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imageFallback(),
                    )
                  : _imageFallback(),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.formatFcfa(dish.priceFcfa),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.primarySoft,
      alignment: Alignment.center,
      child:
          const Icon(Icons.restaurant, color: AppColors.primaryDark, size: 28),
    );
  }
}
