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
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final order = state.orders
                .where((o) => o.id == orderId)
                .cast<Order?>()
                .firstOrNull;
            if (order == null) {
              if (state.status == OrdersViewStatus.loading) {
                return const LoadingView();
              }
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
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Suivi de commande',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('#${order.number}',
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800)),
                          ),
                          _StatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Retrait : ${order.slot.label} · Campus République',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Paiement : ${order.paymentMethod.label} · ${order.paymentIsDemo ? 'simulé (démo)' : 'confirmé'}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ...steps.asMap().entries.map((e) {
                        final i = e.key;
                        final s = e.value;
                        final done = order.status != OrderStatus.cancelled &&
                            i <= currentIndex;
                        final active = order.status != OrderStatus.cancelled &&
                            i == currentIndex;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                      color: done
                                          ? AppColors.primary
                                          : AppColors.borderStrong,
                                      width: 2),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                s.label,
                                style: TextStyle(
                                  fontWeight: active
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: done
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 6),
                      ...order.items.map((i) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                    child: Text(
                                        '${i.quantity} × ${i.dish.name}',
                                        style: const TextStyle(fontSize: 14))),
                                Text(CurrencyFormatter.formatFcfa(i.lineTotal),
                                    style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                          )),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Expanded(
                              child: Text('Total',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w800))),
                          Text(CurrencyFormatter.formatFcfa(order.totalFcfa),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (order.status == OrderStatus.cancelled)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: AppColors.errorSoft,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Text('Cette commande a été annulée.',
                        style: TextStyle(
                            color: AppColors.error,
                            fontWeight: FontWeight.w700)),
                  )
                else
                  const Text(
                    'Vous serez notifié dès que la commande est prête.',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                if (order.status == OrderStatus.received ||
                    order.status == OrderStatus.preparing) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Annuler la commande'),
                          content: const Text(
                              'Voulez-vous annuler cette commande ? L\'annulation est possible jusqu\'à 1 h avant le créneau.'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Non')),
                            ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Oui, annuler')),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        if (!order.canCancel) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Annulation impossible à moins d\'1 h du créneau.')),
                          );
                          return;
                        }
                        await context.read<OrdersCubit>().cancelOrder(order.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Commande annulée')));
                        }
                      }
                    },
                    child: const Text('Annuler la commande'),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.primarySoft;
    Color fg = AppColors.primaryDark;
    if (status == OrderStatus.pickedUp) {
      bg = AppColors.successSoft;
      fg = AppColors.success;
    }
    if (status == OrderStatus.cancelled) {
      bg = AppColors.errorSoft;
      fg = AppColors.error;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(status.label,
          style:
              TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
