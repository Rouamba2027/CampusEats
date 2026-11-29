import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../domain/entities/order.dart';
import '../bloc/orders_cubit.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes commandes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          if (state.status == OrdersViewStatus.loading || state.status == OrdersViewStatus.initial) {
            return const LoadingView(message: 'Chargement des commandes...');
          }
          if (state.status == OrdersViewStatus.error) {
            return ErrorView(message: state.error ?? 'Erreur', onRetry: () => context.read<OrdersCubit>().loadOrders());
          }
          if (state.status == OrdersViewStatus.empty) {
            return const EmptyView(icon: Icons.receipt_long_outlined, title: 'Aucune commande', subtitle: 'Vos commandes apparaîtront ici.');
          }
          final orders = state.filteredOrders;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Wrap(
                  spacing: 8,
                  children: ['Tous', 'Cette semaine', 'Ce mois'].map((f) {
                    final selected = state.filter == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      onSelected: (_) => context.read<OrdersCubit>().setFilter(f),
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w700),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: orders.isEmpty
                    ? const EmptyView(icon: Icons.filter_list_off, title: 'Aucune commande pour ce filtre')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push('/orders/${order.id}'),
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
                                    const SizedBox(height: 6),
                                    Text(order.items.map((i) => '${i.quantity} × ${i.dish.name}').join(' · '), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(DateFormatter.dayMonthTime(order.createdAt), style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                        Text(CurrencyFormatter.formatFcfa(order.totalFcfa), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                                      ],
                                    ),
                                  ],
                                ),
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

  Widget _badge(OrderStatus status) {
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
