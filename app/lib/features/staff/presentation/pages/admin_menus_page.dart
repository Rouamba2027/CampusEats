import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminMenusPage extends StatelessWidget {
  const AdminMenusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Menus'),
        actions: [
          IconButton(
              onPressed: () => context.read<AdminCubit>().loadAll(),
              icon: const Icon(Icons.refresh)),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.menus.isEmpty) {
            return const LoadingView(message: 'Chargement des menus...');
          }
          if (state.status == AdminStatus.error && state.menus.isEmpty) {
            return ErrorView(
                message: state.errorMessage ?? 'Erreur',
                onRetry: () => context.read<AdminCubit>().loadAll());
          }
          if (state.menus.isEmpty) {
            return const EmptyView(
                icon: Icons.restaurant_menu,
                title: 'Aucun menu',
                subtitle: 'Les menus créés apparaîtront ici.');
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.menus.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final menu = state.menus[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${menu.day} — ${menu.title}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('${menu.dishesCount} plat(s)',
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
                        color: menu.isPublished
                            ? AppColors.successSoft
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        menu.isPublished ? 'Publié' : 'Brouillon',
                        style: TextStyle(
                            color: menu.isPublished
                                ? AppColors.success
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12),
                      ),
                    ),
                    IconButton(
                      tooltip: menu.isPublished ? 'Dépublier' : 'Publier',
                      onPressed: () =>
                          context.read<AdminCubit>().togglePublish(menu.id),
                      icon: Icon(
                          menu.isPublished
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: AppColors.primaryDark),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
