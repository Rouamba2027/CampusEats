import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders_cubit.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.status == OrdersViewStatus.loading ||
              state.status == OrdersViewStatus.initial) {
            return const LoadingView(message: 'Chargement des commandes...');
          }
          if (state.status == OrdersViewStatus.error) {
            return ErrorView(
              message: state.error ?? 'Erreur',
              onRetry: () => context.read<OrdersCubit>().loadOrders(),
            );
          }
          if (state.status == OrdersViewStatus.empty) {
            return const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'Aucune commande',
              subtitle: 'Vos commandes apparaîtront ici.',
            );
          }
          final orders = state.filteredOrders;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  children: ['Tous', 'Cette semaine', 'Ce mois'].map((f) {
                    return ChoiceChip(
                      label: Text(f),
                      selected: state.filter == f,
                      onSelected: (_) =>
                          context.read<OrdersCubit>().setFilter(f),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? const EmptyView(
                        icon: Icons.filter_list_off,
                        title: 'Aucune commande pour ce filtre',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return Card(
                            child: ListTile(
                              onTap: () => context.push('/orders/${order.id}'),
                              title: Text(order.number),
                              subtitle: Text(
                                '${DateFormatter.dayMonthTime(order.createdAt)} • ${order.slot.label}\n${order.items.map((i) => i.dish.name).join(', ')}',
                              ),
                              isThreeLine: true,
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    CurrencyFormatter.formatFcfa(
                                      order.totalFcfa,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.status.label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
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
    );
  }
}
