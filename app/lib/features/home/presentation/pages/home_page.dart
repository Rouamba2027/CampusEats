import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final role = user?.role.name ?? 'student';
    final name = user?.fullName ?? 'Étudiant';

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusEats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Bonjour, $name',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Que souhaitez-vous faire aujourd\'hui ?',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          _HomeCard(
            icon: Icons.restaurant_menu,
            title: 'Menu de la semaine',
            subtitle: 'Découvrez les plats disponibles du lundi au vendredi.',
            onTap: () => context.go('/menu'),
          ),
          _HomeCard(
            icon: Icons.shopping_cart_outlined,
            title: 'Panier',
            subtitle: 'Consultez votre panier et validez votre commande.',
            onTap: () => context.go('/cart'),
          ),
          _HomeCard(
            icon: Icons.schedule,
            title: 'Créneaux de retrait',
            subtitle: 'Choisissez un créneau disponible pour récupérer votre repas.',
            onTap: () => context.go('/slots'),
          ),
          _HomeCard(
            icon: Icons.receipt_long_outlined,
            title: 'Mes commandes',
            subtitle: 'Suivez vos commandes et consultez votre historique.',
            onTap: () => context.go('/orders'),
          ),
          if (role == 'staff' || role == 'admin')
            _HomeCard(
              icon: Icons.dashboard_outlined,
              title: 'Espace personnel',
              subtitle: 'Gérez les commandes et les statuts de préparation.',
              onTap: () => context.go('/staff'),
            ),
          if (role == 'admin')
            _HomeCard(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Administration',
              subtitle: 'Gérez les menus, créneaux et membres du personnel.',
              onTap: () => context.go('/admin'),
            ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primaryDark),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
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
