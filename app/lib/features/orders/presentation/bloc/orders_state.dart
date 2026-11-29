part of 'orders_cubit.dart';

enum OrdersViewStatus { initial, loading, success, empty, error }

class OrdersState extends Equatable {
  final OrdersViewStatus status;
  final List<Order> orders;
  final String filter;
  final String? error;

  const OrdersState({
    this.status = OrdersViewStatus.initial,
    this.orders = const [],
    this.filter = 'Tous',
    this.error,
  });

  List<Order> get filteredOrders {
    final now = DateTime.now();
    switch (filter) {
      case 'Cette semaine':
        final start = now.subtract(Duration(days: now.weekday - 1));
        return orders
            .where(
              (o) => o.createdAt.isAfter(
                DateTime(start.year, start.month, start.day),
              ),
            )
            .toList();
      case 'Ce mois':
        return orders
            .where(
              (o) =>
                  o.createdAt.year == now.year &&
                  o.createdAt.month == now.month,
            )
            .toList();
      default:
        return orders;
    }
  }

  OrdersState copyWith({
    OrdersViewStatus? status,
    List<Order>? orders,
    String? filter,
    String? error,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      filter: filter ?? this.filter,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, orders, filter, error];
}
