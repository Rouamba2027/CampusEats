import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/cart_cubit.dart';

class SlotSelectionPage extends StatelessWidget {
  const SlotSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choix du créneau')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.loadingSlots) return const LoadingView(message: 'Chargement des créneaux...');
          if (state.slots.isEmpty) {
            return ErrorView(message: 'Aucun créneau disponible.', onRetry: () => context.read<CartCubit>().loadSlots());
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: _Stepper(current: 1),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Retrait au restaurant universitaire · aujourd\'hui',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: state.slots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final slot = state.slots[index];
                    final selected = state.selectedSlot?.id == slot.id;
                    final borderColor = selected ? AppColors.primary : AppColors.border;
                    final bg = slot.isFull ? AppColors.backgroundAlt : (selected ? const Color(0xFFFBEDE4) : Colors.white);
                    return InkWell(
                      onTap: slot.isFull ? null : () => context.read<CartCubit>().selectSlot(slot),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor, width: selected ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(slot.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text(
                                    slot.isFull ? '0 place sur ${slot.capacity}' : '${slot.remaining} places sur ${slot.capacity}',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              slot.isFull ? 'Complet' : (selected ? 'Sélectionné' : 'Disponible'),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: slot.isFull ? AppColors.error : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: ElevatedButton(
                  onPressed: state.selectedSlot == null ? null : () => context.push('/order-confirmation'),
                  child: const Text('Valider ce créneau'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int current;
  const _Stepper({required this.current});

  @override
  Widget build(BuildContext context) {
    const labels = ['1. Panier', '2. Créneau', '3. Confirmation'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == current;
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: active ? AppColors.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(10)),
              child: Text(labels[i], textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? AppColors.primaryDark : AppColors.textSecondary)),
            ),
          );
        }),
      ),
    );
  }
}
