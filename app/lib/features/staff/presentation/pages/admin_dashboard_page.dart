import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            onPressed: () => context.read<AdminCubit>().loadAll(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.stats == null) {
            return const LoadingView(
              message: 'Chargement du tableau de bord...',
            );
          }
          if (state.status == AdminStatus.error && state.stats == null) {
            return ErrorView(
              message: state.errorMessage ?? 'Erreur',
              onRetry: () => context.read<AdminCubit>().loadAll(),
            );
          }
          final stats = state.stats;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1000 ? 4 : 2;
                  final cardWidth =
                      (constraints.maxWidth - 12 * (columns - 1)) / columns;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatCard(
                        width: cardWidth,
                        label: 'Commandes du jour',
                        value: '${stats?.todayOrdersCount ?? 0}',
                        icon: Icons.shopping_bag_outlined,
                      ),
                      _StatCard(
                        width: cardWidth,
                        label: 'CA estimé',
                        value: CurrencyFormatter.formatFcfa(
                          stats?.todayRevenue ?? 0,
                        ),
                        icon: Icons.monetization_on_outlined,
                      ),
                      _StatCard(
                        width: cardWidth,
                        label: 'Créneaux actifs',
                        value: '${stats?.activeSlotsCount ?? 0}',
                        icon: Icons.schedule,
                      ),
                      _StatCard(
                        width: cardWidth,
                        label: 'Personnel',
                        value: '${stats?.staffCount ?? 0}',
                        icon: Icons.people_outline,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Accès rapide',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _QuickLink(
                icon: Icons.restaurant_menu_outlined,
                label: 'Gérer les menus',
                onTap: () => context.go('/admin/menus'),
              ),
              _QuickLink(
                icon: Icons.schedule_outlined,
                label: 'Gérer les créneaux',
                onTap: () => context.go('/admin/slots'),
              ),
              _QuickLink(
                icon: Icons.people_outline,
                label: 'Gérer les utilisateurs',
                onTap: () => context.go('/admin/users'),
              ),
              _QuickLink(
                icon: Icons.receipt_long_outlined,
                label: 'Voir les commandes',
                onTap: () => context.go('/admin/orders'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primaryDark),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryDark),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
