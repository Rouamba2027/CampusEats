import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../orders/presentation/bloc/orders_cubit.dart';
import '../../../orders/domain/entities/order.dart';
import '../bloc/cart_cubit.dart';

class OrderConfirmationPage extends StatefulWidget {
  const OrderConfirmationPage({super.key});

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  bool _submitting = false;
  PaymentMethod _paymentMethod = PaymentMethod.orangeMoney;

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
        paymentMethod: _paymentMethod,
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
                                        'Restaurant universitaire · Campus République'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('Mode de paiement',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        ...PaymentMethod.values.map(_paymentOption),
                        Container(
                          margin: const EdgeInsets.only(top: 4, bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info_outline, size: 19),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Simulation de paiement pour démonstration : aucun compte mobile ne sera débité.',
                                  style: TextStyle(fontSize: 13, height: 1.35),
                                ),
                              ),
                            ],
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
                        : const Text('Simuler le paiement et confirmer'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _paymentOption(PaymentMethod method) {
    final selected = _paymentMethod == method;
    final icon = switch (method) {
      PaymentMethod.orangeMoney => Icons.phone_android,
      PaymentMethod.moovMoney => Icons.phone_android,
      PaymentMethod.wave => Icons.account_balance_wallet_outlined,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: _submitting ? null : () => setState(() => _paymentMethod = method),
        leading: Icon(icon, color: AppColors.primaryDark),
        title: Text(method.label,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? AppColors.primary : AppColors.textSecondary,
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
