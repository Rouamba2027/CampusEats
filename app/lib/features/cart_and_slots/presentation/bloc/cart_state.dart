part of 'cart_cubit.dart';

class CartState extends Equatable {
  final List<CartItem> items;
  final List<TimeSlot> slots;
  final TimeSlot? selectedSlot;
  final bool loadingSlots;
  final String? error;

  const CartState({
    this.items = const [],
    this.slots = const [],
    this.selectedSlot,
    this.loadingSlots = false,
    this.error,
  });

  int get subtotal => items.fold(0, (sum, i) => sum + i.lineTotal);
  int get total => subtotal;
  int get count => items.fold(0, (sum, i) => sum + i.quantity);

  CartState copyWith({
    List<CartItem>? items,
    List<TimeSlot>? slots,
    TimeSlot? selectedSlot,
    bool clearSelectedSlot = false,
    bool? loadingSlots,
    String? error,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      slots: slots ?? this.slots,
      selectedSlot: clearSelectedSlot
          ? null
          : (selectedSlot ?? this.selectedSlot),
      loadingSlots: loadingSlots ?? this.loadingSlots,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [items, slots, selectedSlot, loadingSlots, error];
}
