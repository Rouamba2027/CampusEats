import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders_cubit.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            if (state.status == OrdersViewStatus.loading ||
                state.status == OrdersViewStatus.initial) {
              return const LoadingView(message: 'Chargement des commandes...');
            }
            if (state.status == OrdersViewStatus.error) {
              return ErrorView(
                  message: state.error ?? 'Erreur',
                  onRetry: () => context.read<OrdersCubit>().loadOrders());
            }
            final active = state.orders
                .where((o) =>
                    o.status == OrderStatus.received ||
                    o.status == OrderStatus.preparing ||
                    o.status == OrderStatus.ready)
                .toList();
            final done = state.orders
                .where((o) =>
                    o.status == OrderStatus.pickedUp ||
                    o.status == OrderStatus.cancelled)
                .toList();
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Mes commandes',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                const SizedBox(height: 16),
                const Text('En cours',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (active.isEmpty)
                  const Text('Aucune commande en cours.',
                      style: TextStyle(color: AppColors.textSecondary))
                else
                  ...active.map((o) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OrderCard(order: o))),
                const SizedBox(height: 8),
                const Text('Terminées',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                if (done.isEmpty)
                  const Text('Aucune commande terminée.',
                      style: TextStyle(color: AppColors.textSecondary))
                else
                  ...done.take(3).map((o) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OrderCard(order: o, compact: true))),
                TextButton(
                  onPressed: () => context.go('/history'),
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft),
                  child: const Text('Voir tout l\'historique'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final bool compact;
  const _OrderCard({required this.order, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/orders/${order.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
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
                        style: const TextStyle(fontWeight: FontWeight.w800))),
                _StatusBadge(status: order.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              compact
                  ? '${_formatDate(order.createdAt)} · ${CurrencyFormatter.formatFcfa(order.totalFcfa)}'
                  : order.items
                      .map((i) => '${i.quantity} × ${i.dish.name}')
                      .join(' · '),
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!compact) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                      child: Text('Retrait ${order.slot.label}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13))),
                  Text(CurrencyFormatter.formatFcfa(order.totalFcfa),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre'
    ];
    return '${d.day} ${months[d.month - 1]}';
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
