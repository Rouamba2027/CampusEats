import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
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
          final order = state.orders.where((o) => o.id == orderId).cast<Order?>().firstOrNull;
          if (order == null) {
            if (state.status == OrdersViewStatus.loading) return const LoadingView();
            return const ErrorView(message: 'Commande introuvable.');
          }
          final steps = [OrderStatus.received, OrderStatus.preparing, OrderStatus.ready, OrderStatus.pickedUp];
          final currentIndex = steps.indexOf(order.status);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order.number, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 24)),
                          _StatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Retrait : ${order.slot.label} · Campus République', style: const TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      ...steps.asMap().entries.map((entry) {
                        final index = entry.key;
                        final status = entry.value;
                        final done = order.status != OrderStatus.cancelled && index <= currentIndex;
                        final active = order.status != OrderStatus.cancelled && index == currentIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: done ? AppColors.primary : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: done ? AppColors.primary : AppColors.borderStrong, width: 2),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                status.label,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                  color: done ? AppColors.textPrimary : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(),
                      const SizedBox(height: 8),
                      ...order.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.quantity} × ${item.dish.name}'),
                                Text(CurrencyFormatter.formatFcfa(item.lineTotal)),
                              ],
                            ),
                          )),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(fontWeight: FontWeight.w800)),
                          Text(CurrencyFormatter.formatFcfa(order.totalFcfa), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (order.status == OrderStatus.cancelled)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.errorSoft, borderRadius: BorderRadius.circular(14)),
                  child: const Text('Cette commande a été annulée.', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 16),
              if (order.status == OrderStatus.received || order.status == OrderStatus.preparing)
                OutlinedButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Annuler la commande'),
                        content: const Text('Voulez-vous annuler cette commande ? L\'annulation est possible jusqu\'à 1 h avant le créneau.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
                          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Oui, annuler')),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      if (!order.canCancel) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Annulation impossible à moins d\'1 h du créneau.')));
                        return;
                      }
                      await context.read<OrdersCubit>().cancelOrder(order.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Commande annulée')));
                      }
                    }
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                  child: const Text('Annuler la commande'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case OrderStatus.received:
      case OrderStatus.preparing:
        bg = AppColors.primarySoft;
        fg = AppColors.primaryDark;
        break;
      case OrderStatus.ready:
      case OrderStatus.pickedUp:
        bg = const Color(0xFFE8F0E4);
        fg = AppColors.success;
        break;
      case OrderStatus.cancelled:
        bg = AppColors.errorSoft;
        fg = AppColors.error;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(status.label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
