import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/cart_cubit.dart';
import '../../domain/entities/time_slot.dart';

class SlotSelectionPage extends StatelessWidget {
  const SlotSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.arrow_back)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Choix du créneau',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _Stepper(active: 1),
                  const SizedBox(height: 12),
                  const Text(
                    'Retrait au restaurant universitaire · aujourd\'hui',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Expanded(child: _body(context, state)),
                  ElevatedButton(
                    onPressed: state.selectedSlot == null
                        ? null
                        : () => context.push('/order-confirmation'),
                    child: const Text('Continuer vers la confirmation'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, CartState state) {
    if (state.loadingSlots) {
      return const LoadingView(message: 'Chargement des créneaux...');
    }
    if (state.slots.isEmpty) {
      return ErrorView(
          message: 'Aucun créneau disponible.',
          onRetry: () => context.read<CartCubit>().loadSlots());
    }
    return ListView.separated(
      itemCount: state.slots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final slot = state.slots[index];
        final selected = state.selectedSlot?.id == slot.id;
        return _SlotCard(
          slot: slot,
          selected: selected,
          onTap: slot.isFull
              ? null
              : () => context.read<CartCubit>().selectSlot(slot),
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final TimeSlot slot;
  final bool selected;
  final VoidCallback? onTap;
  const _SlotCard(
      {required this.slot, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? const Color(0xFFFBEDE4)
        : slot.isFull
            ? AppColors.surfaceAlt
            : AppColors.surface;
    final border = selected
        ? Border.all(color: AppColors.primary, width: 2)
        : Border.all(color: AppColors.border);
    final statusText = slot.isFull
        ? 'Complet'
        : selected
            ? 'Sélectionné'
            : 'Disponible';
    final statusColor = slot.isFull ? AppColors.error : AppColors.success;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: bg, border: border, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(slot.label,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    slot.isFull
                        ? '0 place sur ${slot.capacity}'
                        : '${slot.remaining} places sur ${slot.capacity}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            Text(statusText,
                style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int active;
  const _Stepper({required this.active});

  @override
  Widget build(BuildContext context) {
    const labels = ['1. Panier', '2. Créneau', '3. Confirmation'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final on = i == active;
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: on ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text(labels[i],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      color: on
                          ? AppColors.primaryDark
                          : AppColors.textSecondary)),
            ),
          );
        }),
      ),
    );
  }
}
