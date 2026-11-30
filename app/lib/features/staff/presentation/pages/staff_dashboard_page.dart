import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/staff_cubit.dart';

class StaffDashboardPage extends StatelessWidget {
  const StaffDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<StaffCubit, StaffState>(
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
            final active = state.orders
                .where((o) => o.status == OrderStatus.received ||
                    o.status == OrderStatus.preparing ||
                    o.status == OrderStatus.ready)
                .toList();
            active.sort((a, b) {
              final ad = a.slot.date ?? a.createdAt;
              final bd = b.slot.date ?? b.createdAt;
              final byDate = ad.compareTo(bd);
              return byDate != 0 ? byDate : a.slot.label.compareTo(b.slot.label);
            });
            final nextSlot = active.isEmpty ? null : active.first.slot;
            final nextOrders = nextSlot == null
                ? <Order>[]
                : active.where((o) => o.slot.id == nextSlot.id).toList();
            return RefreshIndicator(
              onRefresh: () => context.read<StaffCubit>().load(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text('Tableau de bord',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      Text(_today(),
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                        child: _StatCard(
                            label: 'Reçues',
                            value: state.count(OrderStatus.received))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _StatCard(
                            label: 'En préparation',
                            value: state.count(OrderStatus.preparing))),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: _StatCard(
                            label: 'Prêtes',
                            value: state.count(OrderStatus.ready))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _StatCard(
                            label: 'Récupérées',
                            value: state.count(OrderStatus.pickedUp))),
                  ]),
                  const SizedBox(height: 20),
                  Text(
                    nextSlot == null
                        ? 'Prochain créneau'
                        : 'Prochain créneau · ${nextSlot.label}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (nextOrders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text('Aucune commande à préparer.'),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < nextOrders.length; i++) ...[
                            _NextOrderTile(order: nextOrders[i]),
                            if (i < nextOrders.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static String _today() {
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];
    final date = DateTime.now();
    return '${date.day} ${months[date.month - 1]}';
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
          Text('$value',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _NextOrderTile extends StatelessWidget {
  final Order order;
  const _NextOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final details = order.items
        .map((item) => '${item.quantity} × ${item.dish.name}')
        .join(' · ');
    return InkWell(
      onTap: () => context.push('/staff/orders/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                  child: Text('${order.number} · ${order.customerName}',
                      style: const TextStyle(fontWeight: FontWeight.w800))),
              _StatusBadge(status: order.status),
            ]),
            const SizedBox(height: 7),
            Text('$details · ${CurrencyFormatter.formatFcfa(order.totalFcfa)}',
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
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
    final isPickedUp = status == OrderStatus.pickedUp;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPickedUp ? AppColors.successSoft : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(status.label,
          style: TextStyle(
              color: isPickedUp ? AppColors.success : AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: 12)),
    );
  }
}
