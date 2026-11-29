import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/staff_cubit.dart';

class StaffDashboardPage extends StatelessWidget {
  const StaffDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Se déconnecter', onPressed: () => context.read<AuthCubit>().logout()),
        ],
      ),
      body: BlocBuilder<StaffCubit, StaffState>(
        builder: (context, state) {
          if (state.status == StaffStatus.loading || state.status == StaffStatus.initial) {
            return const LoadingView();
          }
          if (state.status == StaffStatus.error) {
            return ErrorView(message: state.error ?? 'Erreur', onRetry: () => context.read<StaffCubit>().load());
          }
          final slots = ['Tous', ...{...state.orders.map((o) => o.slot.label)}];
          final orders = state.filteredOrders;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _Kpi(label: 'Reçues', value: '${state.count(OrderStatus.received)}'),
                  _Kpi(label: 'En préparation', value: '${state.count(OrderStatus.preparing)}'),
                  _Kpi(label: 'Prêtes', value: '${state.count(OrderStatus.ready)}'),
                  _Kpi(label: 'Récupérées', value: '${state.count(OrderStatus.pickedUp)}'),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: state.slotFilter ?? 'Tous',
                decoration: const InputDecoration(labelText: 'Filtrer par créneau'),
                items: slots.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => context.read<StaffCubit>().setSlotFilter(v),
              ),
              const SizedBox(height: 16),
              ...orders.map((order) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(order.number, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                              _badge(order.status),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('Créneau: ${order.slot.label} · ${CurrencyFormatter.formatFcfa(order.totalFcfa)}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (order.status == OrderStatus.received)
                                ElevatedButton(onPressed: () => context.read<StaffCubit>().updateStatus(order.id, OrderStatus.preparing), style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)), child: const Text('Lancer la préparation')),
                              if (order.status == OrderStatus.preparing)
                                ElevatedButton(onPressed: () => context.read<StaffCubit>().updateStatus(order.id, OrderStatus.ready), style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)), child: const Text('Marquer prête')),
                              if (order.status == OrderStatus.ready)
                                OutlinedButton(onPressed: () => context.read<StaffCubit>().updateStatus(order.id, OrderStatus.pickedUp), style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)), child: const Text('Récupérée')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }

  Widget _badge(OrderStatus status) {
    Color bg; Color fg;
    switch (status) {
      case OrderStatus.received:
      case OrderStatus.preparing:
        bg = AppColors.primarySoft; fg = AppColors.primaryDark; break;
      case OrderStatus.ready:
      case OrderStatus.pickedUp:
        bg = const Color(0xFFE8F0E4); fg = AppColors.success; break;
      case OrderStatus.cancelled:
        bg = AppColors.errorSoft; fg = AppColors.error; break;
    }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)), child: Text(status.label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)));
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  const _Kpi({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
