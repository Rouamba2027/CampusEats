import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/presentation/bloc/orders_cubit.dart';
import '../bloc/cart_cubit.dart';

class OrderConfirmationPage extends StatefulWidget {
  const OrderConfirmationPage({super.key});

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  Order? _order;
  String? _errorMessage;
  bool _creating = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _createOrder());
  }

  Future<void> _createOrder() async {
    final cartCubit = context.read<CartCubit>();
    final ordersCubit = context.read<OrdersCubit>();
    final cart = cartCubit.state;
    final slot = cart.selectedSlot;
    if (slot == null || cart.items.isEmpty) {
      setState(() {
        _errorMessage =
            'Le panier est vide ou aucun créneau n\'a été sélectionné.';
        _creating = false;
      });
      return;
    }

    try {
      final order = await ordersCubit.placeOrder(
          items: cart.items, slot: slot, totalFcfa: cart.total);
      cartCubit.clear();
      if (!mounted) return;
      setState(() {
        _order = order;
        _creating = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _creating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmation')),
      body: _creating
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 56, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage ?? 'Impossible de créer la commande.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                            onPressed: () => context.go('/cart'),
                            child: const Text('Retour au panier')),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const _Stepper(current: 2),
                    const SizedBox(height: 16),
                    ..._order!.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      item.dish.imageUrl,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(width: 56, height: 56, color: AppColors.backgroundAlt, child: const Icon(Icons.restaurant)),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.dish.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 2),
                                        Text('${CurrencyFormatter.formatFcfa(item.dish.priceFcfa)} · Quantité : ${item.quantity}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFFE8F0E4), borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Retrait aujourd\'hui · ${_order!.slot.label}', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          const Text('Restaurant universitaire · Campus République', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                          const SizedBox(height: 2),
                          const Text('Précommande : le paiement se fait au retrait.', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        Text(CurrencyFormatter.formatFcfa(_order!.totalFcfa), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: () => context.go('/orders/${_order!.id}'), child: const Text('Confirmer la commande')),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => context.go('/home'), child: const Text('Retour à l\'accueil')),
                  ],
                ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int current;
  const _Stepper({required this.current});
  @override
  Widget build(BuildContext context) {
    const labels = ['1. Panier', '2. Créneau', '3. Confirmation'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == current;
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: active ? AppColors.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(10)),
              child: Text(labels[i], textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? AppColors.primaryDark : AppColors.textSecondary)),
            ),
          );
        }),
      ),
    );
  }
}
