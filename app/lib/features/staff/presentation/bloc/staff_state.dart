part of 'staff_cubit.dart';

enum StaffStatus { initial, loading, success, error }

class StaffState extends Equatable {
  final StaffStatus status;
  final List<Order> orders;
  final String? slotFilter;
  final String? error;

  const StaffState({
    this.status = StaffStatus.initial,
    this.orders = const [],
    this.slotFilter,
    this.error,
  });

  List<Order> get filteredOrders {
    if (slotFilter == null || slotFilter == 'Tous') return orders;
    return orders.where((o) => o.slot.label == slotFilter).toList();
  }

  int count(OrderStatus status) =>
      orders.where((o) => o.status == status).length;

  StaffState copyWith({
    StaffStatus? status,
    List<Order>? orders,
    String? slotFilter,
    bool clearSlotFilter = false,
    String? error,
  }) {
    return StaffState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      slotFilter: clearSlotFilter ? null : (slotFilter ?? this.slotFilter),
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, orders, slotFilter, error];
}
