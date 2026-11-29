import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
        items: cart.items,
        slot: slot,
        totalFcfa: cart.total,
      );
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
                        const Icon(Icons.error_outline, size: 56),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage ?? 'Impossible de créer la commande.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/cart'),
                          child: const Text('Retour au panier'),
                        ),
                      ],
                    ),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.check_circle,
                          color: Colors.green, size: 72),
                      const SizedBox(height: 16),
                      Text(
                        'Commande confirmée',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _row('Numéro', _order!.number),
                              const SizedBox(height: 8),
                              _row('Créneau', _order!.slot.label),
                              const SizedBox(height: 8),
                              _row(
                                'Total',
                                CurrencyFormatter.formatFcfa(_order!.totalFcfa),
                              ),
                              const SizedBox(height: 8),
                              _row('Statut', _order!.status.label),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () => context.go('/orders'),
                        child: const Text('Suivre ma commande'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => context.go('/menu'),
                        child: const Text('Retour au menu'),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
