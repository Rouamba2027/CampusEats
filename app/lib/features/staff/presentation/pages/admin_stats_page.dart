import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminStatsPage extends StatelessWidget {
  const AdminStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Statistiques'),
        actions: [
          IconButton(
              onPressed: () => context.read<AdminCubit>().loadAll(),
              icon: const Icon(Icons.refresh))
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.stats == null) {
            return const LoadingView(message: 'Chargement des statistiques...');
          }
          if (state.status == AdminStatus.error && state.stats == null) {
            return ErrorView(
                message: state.errorMessage ?? 'Erreur',
                onRetry: () => context.read<AdminCubit>().loadAll());
          }
          final stats = state.stats;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatTile(
                  icon: Icons.shopping_bag_outlined,
                  label: 'Commandes du jour',
                  value: '${stats?.todayOrdersCount ?? 0}'),
              _StatTile(
                  icon: Icons.monetization_on_outlined,
                  label: 'Chiffre d\'affaires estimé',
                  value:
                      CurrencyFormatter.formatFcfa(stats?.todayRevenue ?? 0)),
              _StatTile(
                  icon: Icons.schedule,
                  label: 'Créneaux actifs',
                  value: '${stats?.activeSlotsCount ?? 0}'),
              _StatTile(
                  icon: Icons.people_outline,
                  label: 'Membres du personnel',
                  value: '${stats?.staffCount ?? 0}'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14)),
                child: const Text(
                  'Les statistiques affichées sont basées sur les données disponibles via l\'API admin (/admin/stats).',
                  style: TextStyle(color: AppColors.primaryDark, fontSize: 13),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryDark),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(value,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        ],
      ),
    );
  }
}
