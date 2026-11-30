import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/admin_cubit.dart';
import 'admin_shell.dart';

class AdminSlotsPage extends StatelessWidget {
  const AdminSlotsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Créneaux'),
        actions: [
          IconButton(
              onPressed: () => context.read<AdminCubit>().loadAll(),
              icon: const Icon(Icons.refresh))
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state.status == AdminStatus.loading && state.slots.isEmpty) {
            return const LoadingView(message: 'Chargement des créneaux...');
          }
          if (state.status == AdminStatus.error && state.slots.isEmpty) {
            return ErrorView(
                message: state.errorMessage ?? 'Erreur',
                onRetry: () => context.read<AdminCubit>().loadAll());
          }
          if (state.slots.isEmpty) {
            return const EmptyView(
                icon: Icons.schedule,
                title: 'Aucun créneau',
                subtitle: 'Ajoutez un créneau pour commencer.');
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: state.slots.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final slot = state.slots[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(slot.label,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(
                              '${slot.reserved}/${slot.capacity} réservés • ${slot.remaining} restantes',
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
                          color: slot.isFull
                              ? AppColors.errorSoft
                              : AppColors.successSoft,
                          borderRadius: BorderRadius.circular(99)),
                      child: Text(slot.isFull ? 'Complet' : 'Ouvert',
                          style: TextStyle(
                              color: slot.isFull
                                  ? AppColors.error
                                  : AppColors.success,
                              fontWeight: FontWeight.w700,
                              fontSize: 12)),
                    ),
                    IconButton(
                      tooltip: 'Fermer',
                      icon: const Icon(Icons.block, color: AppColors.error),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Fermer le créneau'),
                            content: Text('Fermer ${slot.label} ?'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Annuler')),
                              ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Fermer')),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          context.read<AdminCubit>().closeSlot(slot.id);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSlotDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau créneau'),
      ),
    );
  }

  void _showAddSlotDialog(BuildContext context) {
    final startController = TextEditingController(text: '12h00');
    final endController = TextEditingController(text: '13h00');
    final capController = TextEditingController(text: '30');
    final formKey = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter un créneau'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                  controller: startController,
                  decoration:
                      const InputDecoration(labelText: 'Début (ex: 12h00)'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null),
              const SizedBox(height: 10),
              TextFormField(
                  controller: endController,
                  decoration:
                      const InputDecoration(labelText: 'Fin (ex: 13h00)'),
                  validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null),
              const SizedBox(height: 10),
              TextFormField(
                  controller: capController,
                  decoration: const InputDecoration(labelText: 'Capacité'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0
                      ? 'Capacité invalide'
                      : null),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context.read<AdminCubit>().createSlot(
                  startTime: startController.text.trim(),
                  endTime: endController.text.trim(),
                  capacity: int.parse(capController.text.trim()));
              Navigator.pop(ctx);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
