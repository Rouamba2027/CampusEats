import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../orders/presentation/bloc/orders_cubit.dart';
import '../bloc/cart_cubit.dart';

class OrderConfirmationPage extends StatefulWidget {
  const OrderConfirmationPage({super.key});

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  bool _submitting = false;

  Future<void> _confirm() async {
    final cartCubit = context.read<CartCubit>();
    final ordersCubit = context.read<OrdersCubit>();
    final cart = cartCubit.state;
    final slot = cart.selectedSlot;
    if (slot == null || cart.items.isEmpty) return;
    setState(() => _submitting = true);
    try {
      final order = await ordersCubit.placeOrder(
        items: cart.items,
        slot: slot,
        totalFcfa: cart.total,
      );
      cartCubit.clear();
      if (!mounted) return;
      context.go('/orders/${order.id}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, state) {
            final slot = state.selectedSlot;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                          onPressed: _submitting ? null : () => context.pop(),
                          icon: const Icon(Icons.arrow_back)),
                      const SizedBox(width: 4),
                      Text(
                        'Confirmation',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _Stepper(active: 2),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(
                      children: [
                        ...state.items.map((item) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: item.dish.imageUrl.isNotEmpty
                                          ? Image.network(item.dish.imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  _fallback())
                                          : _fallback(),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.dish.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800)),
                                        Text(
                                          '${CurrencyFormatter.formatFcfa(item.dish.priceFcfa)} · Quantité : ${item.quantity}',
                                          style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.successSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  height: 1.5),
                              children: [
                                TextSpan(
                                  text:
                                      'Retrait aujourd\'hui · ${slot?.label ?? '-'}\n',
                                  style: const TextStyle(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w800),
                                ),
                                const TextSpan(
                                    text:
                                        'Restaurant universitaire · Campus République\n'),
                                const TextSpan(
                                    text:
                                        'Précommande : le paiement se fait au retrait.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                      Text(CurrencyFormatter.formatFcfa(state.total),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed:
                        _submitting || slot == null || state.items.isEmpty
                            ? null
                            : _confirm,
                    child: _submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Confirmer la commande'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _fallback() => Container(
      color: AppColors.primarySoft,
      child: const Icon(Icons.restaurant, color: AppColors.primaryDark));
}

class _Stepper extends StatelessWidget {
  final int active;
  const _Stepper({required this.active});

  @override
  Widget build(BuildContext context) {
    const labels = ['1. Panier', '2. Créneau', '3. Confirmation'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final on = i == active;
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: on ? AppColors.primarySoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: Text(labels[i],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                      color: on
                          ? AppColors.primaryDark
                          : AppColors.textSecondary)),
            ),
          );
        }),
      ),
    );
  }
}
