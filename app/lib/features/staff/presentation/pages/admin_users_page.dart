import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Utilisateurs'),
        actions: [
          IconButton(
              onPressed: () => context.read<AdminCubit>().loadAll(),
              icon: const Icon(Icons.refresh))
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.staff.isEmpty) {
            return const LoadingView(message: 'Chargement des utilisateurs...');
          }
          if (state.status == AdminStatus.error && state.staff.isEmpty) {
            return ErrorView(
                message: state.errorMessage ?? 'Erreur',
                onRetry: () => context.read<AdminCubit>().loadAll());
          }
          if (state.staff.isEmpty) {
            return const EmptyView(
                icon: Icons.people_outline,
                title: 'Aucun utilisateur',
                subtitle: 'Le personnel/admin apparaîtra ici.');
          }
          final users = state.staff.where((user) {
            if (_filter == 1) return user.role.name == 'student';
            if (_filter == 2) return user.role.name != 'student';
            return true;
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(['Tous', 'Étudiants', 'Personnel'][i]),
                        selected: _filter == i,
                        onSelected: (_) => setState(() => _filter = i),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
              final user = users[index];
              final isAdmin = user.role.name == 'admin';
              return InkWell(
                onTap: () => context.push('/admin/users/${user.id}'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: isAdmin
                            ? AppColors.warningSoft
                            : AppColors.primarySoft,
                        child: Icon(
                            isAdmin ? Icons.admin_panel_settings : Icons.person,
                            color: isAdmin
                                ? AppColors.warning
                                : AppColors.primaryDark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.fullName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(user.email,
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: isAdmin
                                ? AppColors.warningSoft
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(99)),
                        child: Text(user.role.name == 'student'
                            ? (user.isActive ? 'Étudiant' : 'À valider')
                            : (isAdmin ? 'Admin' : 'Personnel'),
                            style: TextStyle(
                                color: !user.isActive
                                    ? AppColors.warning
                                    : isAdmin
                                    ? AppColors.warning
                                    : AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStaffDialog(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
      ),
    );
  }

  void _showAddStaffDialog(BuildContext context) {
    final fullName = TextEditingController();
    final identifier = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();
    String role = 'staff';
    final formKey = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ajouter un membre'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                      controller: fullName,
                      decoration:
                          const InputDecoration(labelText: 'Nom complet'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requis' : null),
                  const SizedBox(height: 10),
                  TextFormField(
                      controller: identifier,
                      decoration:
                          const InputDecoration(labelText: 'Identifiant')),
                  const SizedBox(height: 10),
                  TextFormField(
                      controller: email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Email invalide'
                          : null),
                  const SizedBox(height: 10),
                  TextFormField(
                      controller: password,
                      decoration:
                          const InputDecoration(labelText: 'Mot de passe'),
                      obscureText: true,
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Min 6 caractères'
                          : null),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Rôle'),
                    items: const [
                      DropdownMenuItem(
                          value: 'staff', child: Text('Personnel')),
                      DropdownMenuItem(
                          value: 'admin', child: Text('Administrateur')),
                    ],
                    onChanged: (v) => setDialogState(() => role = v ?? 'staff'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final ok = await context.read<AdminCubit>().addStaff(
                      fullName: fullName.text.trim(),
                      identifier: identifier.text.trim(),
                      email: email.text.trim(),
                      password: password.text,
                      role: role,
                    );
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}
