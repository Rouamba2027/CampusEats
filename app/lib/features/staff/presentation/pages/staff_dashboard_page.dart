import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/staff_cubit.dart';

class StaffDashboardPage extends StatelessWidget {
  const StaffDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: BlocBuilder<StaffCubit, StaffState>(
        builder: (context, state) {
          if (state.status == StaffStatus.loading ||
              state.status == StaffStatus.initial) {
            return const LoadingView();
          }
          if (state.status == StaffStatus.error) {
            return ErrorView(
              message: state.error ?? 'Erreur',
              onRetry: () => context.read<StaffCubit>().load(),
            );
          }
          final slots = [
            'Tous',
            ...{...state.orders.map((o) => o.slot.label)},
          ];
          final orders = state.filteredOrders;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _counter(
                    context,
                    'Reçues',
                    state.count(OrderStatus.received),
                  ),
                  _counter(
                    context,
                    'En préparation',
                    state.count(OrderStatus.preparing),
                  ),
                  _counter(context, 'Prêtes', state.count(OrderStatus.ready)),
                  _counter(
                    context,
                    'À récupérer',
                    state.count(OrderStatus.ready),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: state.slotFilter ?? 'Tous',
                decoration: const InputDecoration(
                  labelText: 'Filtrer par créneau',
                ),
                items: slots
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => context.read<StaffCubit>().setSlotFilter(v),
              ),
              const SizedBox(height: 16),
              ...orders.map(
                (order) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.number,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(label: Text(order.status.label)),
                          ],
                        ),
                        Text(order.customerName),
                        Text(
                          'Créneau: ${order.slot.label} • ${CurrencyFormatter.formatFcfa(order.totalFcfa)}',
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (order.status == OrderStatus.received)
                              ElevatedButton(
                                onPressed: () =>
                                    context.read<StaffCubit>().updateStatus(
                                          order.id,
                                          OrderStatus.preparing,
                                        ),
                                child: const Text('En préparation'),
                              ),
                            if (order.status == OrderStatus.preparing)
                              ElevatedButton(
                                onPressed: () => context
                                    .read<StaffCubit>()
                                    .updateStatus(order.id, OrderStatus.ready),
                                child: const Text('Marquer prête'),
                              ),
                            if (order.status == OrderStatus.ready)
                              OutlinedButton(
                                onPressed: () =>
                                    context.read<StaffCubit>().updateStatus(
                                          order.id,
                                          OrderStatus.pickedUp,
                                        ),
                                child: const Text('Récupérée'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _counter(BuildContext context, String label, int value) {
    return SizedBox(
      width: 150,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                '$value',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}
