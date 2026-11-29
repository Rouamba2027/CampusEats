import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/bloc/orders_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final role = user?.role.name ?? 'student';
    final name = user?.fullName.split(' ').first ?? 'Étudiant';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.restaurant, color: AppColors.primaryDark, size: 22),
            const SizedBox(width: 8),
            Text('CampusEats', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.primaryDark, fontSize: 20)),
          ],
        ),
        actions: [
          IconButton(onPressed: () => context.go('/orders'), icon: const Icon(Icons.notifications_none_rounded)),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
            child: ElevatedButton(
              onPressed: () => context.go('/cart'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
              child: const Text('Panier'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('Bonjour $name', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30)),
          const SizedBox(height: 16),
          BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final active = state.orders.where((o) => o.status == OrderStatus.received || o.status == OrderStatus.preparing || o.status == OrderStatus.ready).cast<Order?>().firstOrNull;
              if (active == null) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('COMMANDE EN COURS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => context.go('/orders/${active.id}'),
                            child: Text('${active.number} · retrait ${active.slot.label}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(99)),
                          child: Text(active.status.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryDark)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          Container(
            height: 190,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: AppColors.textPrimary),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?w=1200',
                  fit: BoxFit.cover,
                  color: Colors.black.withOpacity(0.25),
                  colorBlendMode: BlendMode.darken,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                const Positioned(
                  left: 18,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('À LA UNE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      Text('Les saveurs\nde chez nous', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Shortcut(icon: Icons.restaurant_menu, title: 'Menu de la semaine', subtitle: 'Découvrez les plats disponibles.', onTap: () => context.go('/menu')),
          _Shortcut(icon: Icons.shopping_cart_outlined, title: 'Panier', subtitle: 'Consultez votre panier et validez.', onTap: () => context.go('/cart')),
          _Shortcut(icon: Icons.schedule, title: 'Créneaux de retrait', subtitle: 'Choisissez un créneau disponible.', onTap: () => context.go('/slots')),
          _Shortcut(icon: Icons.receipt_long_outlined, title: 'Mes commandes', subtitle: 'Suivez vos commandes et l\'historique.', onTap: () => context.go('/orders')),
          if (role == 'staff' || role == 'admin')
            _Shortcut(icon: Icons.dashboard_outlined, title: 'Espace personnel', subtitle: 'Gérez les commandes et statuts.', onTap: () => context.go('/staff')),
          if (role == 'admin')
            _Shortcut(icon: Icons.admin_panel_settings_outlined, title: 'Administration', subtitle: 'Gérez menus, créneaux et personnel.', onTap: () => context.go('/admin')),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Shortcut({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primaryDark)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
