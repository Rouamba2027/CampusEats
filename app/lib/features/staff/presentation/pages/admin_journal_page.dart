import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/staff_cubit.dart';
import 'admin_shell.dart';

class AdminJournalPage extends StatelessWidget {
  const AdminJournalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: AdminShell.menuButton(),
        title: const Text('Journal'),
        actions: [
          IconButton(
            onPressed: () => context.read<StaffCubit>().load(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<StaffCubit, StaffState>(
        builder: (context, state) {
          if (state.status == StaffStatus.loading ||
              state.status == StaffStatus.initial) {
            return const LoadingView(message: 'Chargement du journal...');
          }
          if (state.status == StaffStatus.error) {
            return ErrorView(
              message: state.error ?? 'Erreur',
              onRetry: () => context.read<StaffCubit>().load(),
            );
          }

          final events = state.orders
              .map(
                (order) => _JournalEvent(
                  orderNumber: order.number,
                  customer: order.customerName,
                  statusLabel: order.status.label,
                  timestamp: order.createdAt,
                ),
              )
              .toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

          if (events.isEmpty) {
            return const EmptyView(
              icon: Icons.history_outlined,
              title: 'Journal vide',
              subtitle: 'Les événements de commandes apparaîtront ici.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final e = events[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.receipt_long,
                        color: AppColors.primaryDark, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.orderNumber} — ${e.statusLabel}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.customer,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatTime(e.timestamp),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)} ${two(local.hour)}:${two(local.minute)}';
  }
}

class _JournalEvent {
  final String orderNumber;
  final String customer;
  final String statusLabel;
  final DateTime timestamp;
  const _JournalEvent({
    required this.orderNumber,
    required this.customer,
    required this.statusLabel,
    required this.timestamp,
  });
}
