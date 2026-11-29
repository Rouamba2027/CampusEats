import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders_cubit.dart';

class OrderTrackingPage extends StatelessWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suivi de commande')),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final order = state.orders
              .where((o) => o.id == orderId)
              .cast<Order?>()
              .firstOrNull;
          if (order == null) {
            if (state.status == OrdersViewStatus.loading)
              return const LoadingView();
            return const ErrorView(message: 'Commande introuvable.');
          }
          final steps = [
            OrderStatus.received,
            OrderStatus.preparing,
            OrderStatus.ready,
            OrderStatus.pickedUp,
          ];
          final currentIndex = steps.indexOf(order.status);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.number,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Créneau: ${order.slot.label}'),
                      Text(
                        'Total: ${CurrencyFormatter.formatFcfa(order.totalFcfa)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final status = entry.value;
                      final done = order.status == OrderStatus.cancelled
                          ? false
                          : index <= currentIndex;
                      return ListTile(
                        leading: Icon(
                          done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: done ? Colors.green : Colors.grey,
                        ),
                        title: Text(status.label),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (order.status == OrderStatus.cancelled)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Cette commande a été annulée.'),
                  ),
                ),
              const SizedBox(height: 16),
              if (order.status == OrderStatus.received ||
                  order.status == OrderStatus.preparing)
                OutlinedButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Annuler la commande'),
                        content: const Text(
                          'Voulez-vous annuler cette commande ? L\'annulation est possible jusqu\'à 1 h avant le créneau.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Non'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Oui, annuler'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      if (!order.canCancel) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Annulation impossible à moins d\'1 h du créneau.',
                            ),
                          ),
                        );
                        return;
                      }
                      await context.read<OrdersCubit>().cancelOrder(order.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Commande annulée')),
                        );
                      }
                    }
                  },
                  child: const Text('Annuler la commande'),
                ),
            ],
          );
        },
      ),
    );
  }
}
