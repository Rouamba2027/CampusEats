import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminUserDetailPage extends StatelessWidget {
  final String userId;
  const AdminUserDetailPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          leading: AdminShell.menuButton(),
          title: const Text('Détail utilisateur')),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          final user = state.staff.where((u) => u.id == userId).firstOrNull;
          if (user == null) {
            if (state.status == AdminStatus.loading) return const LoadingView();
            return ErrorView(
                message: 'Utilisateur introuvable.',
                onRetry: () => context.read<AdminCubit>().loadAll());
          }
          final isAdmin = user.role.name == 'admin';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: isAdmin
                          ? AppColors.warningSoft
                          : AppColors.primarySoft,
                      child: Icon(
                          isAdmin ? Icons.admin_panel_settings : Icons.person,
                          color: isAdmin
                              ? AppColors.warning
                              : AppColors.primaryDark,
                          size: 30),
                    ),
                    const SizedBox(height: 12),
                    Text(user.fullName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 20)),
                    const SizedBox(height: 4),
                    Text(
                        user.role.name == 'student'
                            ? 'Étudiant'
                            : (isAdmin ? 'Administrateur' : 'Personnel'),
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _row('Email', user.email),
              _row('Identifiant', user.identifier ?? '-'),
              _row('Rôle', user.role.name),
              _row('Statut', user.isActive ? 'Actif' : 'En attente / suspendu'),
              const SizedBox(height: 8),
              if (!user.isActive)
                ElevatedButton(
                  onPressed: () => context
                      .read<AdminCubit>()
                      .setUserActive(user.id, true),
                  child: const Text('Valider le compte'),
                )
              else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                  ),
                  onPressed: () => context
                      .read<AdminCubit>()
                      .setUserActive(user.id, false),
                  child: const Text('Suspendre l’accès'),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          SizedBox(
              width: 110,
              child: Text(label,
                  style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
