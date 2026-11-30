import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/staff_cubit.dart';

class StaffOrderDetailPage extends StatelessWidget {
  final String orderId;
  const StaffOrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail commande')),
      body: BlocBuilder<StaffCubit, StaffState>(
        builder: (context, state) {
          final order = state.orders
              .where((o) => o.id == orderId)
              .cast<Order?>()
              .firstOrNull;
          if (order == null) {
            if (state.status == StaffStatus.loading) {
              return const LoadingView();
            }
            return ErrorView(
              message: 'Commande introuvable.',
              onRetry: () => context.read<StaffCubit>().load(),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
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
                          child: Text(
                            order.number,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _StatusChip(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(label: 'Étudiant', value: order.customerName),
                    _InfoRow(label: 'Créneau', value: order.slot.label),
                    _InfoRow(
                      label: 'Paiement',
                      value:
                          '${order.paymentMethod.label} · ${order.paymentIsDemo ? 'simulé (démo)' : 'confirmé'}',
                    ),
                    _InfoRow(
                      label: 'Total',
                      value: CurrencyFormatter.formatFcfa(order.totalFcfa),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Plats commandés',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity} × ${item.dish.name}',
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatFcfa(item.lineTotal),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Mettre à jour le statut',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (order.status == OrderStatus.received)
                    ElevatedButton(
                      onPressed: () => context
                          .read<StaffCubit>()
                          .updateStatus(order.id, OrderStatus.preparing),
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
                      onPressed: () => context
                          .read<StaffCubit>()
                          .updateStatus(order.id, OrderStatus.pickedUp),
                      child: const Text('Récupérée'),
                    ),
                  if (order.status == OrderStatus.received ||
                      order.status == OrderStatus.preparing)
                    OutlinedButton(
                      onPressed: () => context
                          .read<StaffCubit>()
                          .updateStatus(order.id, OrderStatus.cancelled),
                      child: const Text('Annuler'),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final OrderStatus status;
  const _StatusChip({required this.status});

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
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
