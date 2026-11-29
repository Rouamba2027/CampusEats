import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_state_widgets.dart';
import '../bloc/cart_cubit.dart';

class SlotSelectionPage extends StatelessWidget {
  const SlotSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choisir un créneau')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.loadingSlots)
            return const LoadingView(message: 'Chargement des créneaux...');
          if (state.slots.isEmpty) {
            return ErrorView(
              message: 'Aucun créneau disponible.',
              onRetry: () => context.read<CartCubit>().loadSlots(),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.slots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final slot = state.slots[index];
                    final selected = state.selectedSlot?.id == slot.id;
                    return Card(
                      color: selected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: ListTile(
                        onTap: slot.isFull
                            ? null
                            : () => context.read<CartCubit>().selectSlot(slot),
                        title: Text(slot.label),
                        subtitle: Text(
                          slot.isFull
                              ? 'Complet'
                              : '${slot.remaining} places restantes',
                        ),
                        trailing: slot.isFull
                            ? const Chip(label: Text('Complet'))
                            : Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                              ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: state.selectedSlot == null
                      ? null
                      : () => context.push('/order-confirmation'),
                  child: const Text('Confirmer la commande'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
