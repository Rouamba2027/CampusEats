import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_state_widgets.dart';
import '../../../cart_and_slots/presentation/bloc/cart_cubit.dart';
import '../../domain/entities/dish.dart';
import '../../domain/repositories/menu_repository.dart';
import '../bloc/menu_cubit.dart';

class DishDetailPage extends StatefulWidget {
  final String dishId;
  final MenuRepository menuRepository;

  const DishDetailPage({
    super.key,
    required this.dishId,
    required this.menuRepository,
  });

  @override
  State<DishDetailPage> createState() => _DishDetailPageState();
}

class _DishDetailPageState extends State<DishDetailPage> {
  Dish? _dish;
  bool _loading = true;
  bool _updatingFavorite = false;
  String? _error;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dish = await widget.menuRepository.getDishById(widget.dishId);
      if (!mounted) return;
      setState(() {
        _dish = dish;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger le plat.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: LoadingView());
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorView(message: _error!, onRetry: _load),
      );
    }
    final dish = _dish!;
    return Scaffold(
      appBar: AppBar(
        title: Text(dish.name),
        actions: [
          IconButton(
            icon: Icon(
              dish.isFavorite ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: _updatingFavorite
                ? null
                : () async {
                    setState(() => _updatingFavorite = true);
                    try {
                      await context.read<MenuCubit>().toggleFavorite(dish.id);
                      if (!mounted) return;
                      await _load();
                    } on Exception catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              error.toString().replaceFirst('Exception: ', ''),
                            ),
                          ),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _updatingFavorite = false);
                    }
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              dish.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: Colors.grey[200],
                child: const Icon(Icons.restaurant, size: 64),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  dish.name,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Chip(label: Text(dish.day)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.formatFcfa(dish.priceFcfa),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Text(dish.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Quantité', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              IconButton(
                onPressed:
                    _quantity > 1 ? () => setState(() => _quantity--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_quantity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: dish.isAvailable
                ? () {
                    context.read<CartCubit>().addDish(
                          dish,
                          quantity: _quantity,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${dish.name} ajouté au panier')),
                    );
                  }
                : null,
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Ajouter au panier'),
          ),
        ],
      ),
    );
  }
}
