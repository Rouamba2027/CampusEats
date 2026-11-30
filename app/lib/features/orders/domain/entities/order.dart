import 'package:equatable/equatable.dart';

import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';

enum OrderStatus { received, preparing, ready, pickedUp, cancelled }

enum PaymentMethod { orangeMoney, moovMoney, wave }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.orangeMoney => 'Orange Money',
        PaymentMethod.moovMoney => 'Moov Money',
        PaymentMethod.wave => 'Wave',
      };

  String get apiValue => switch (this) {
        PaymentMethod.orangeMoney => 'orange_money',
        PaymentMethod.moovMoney => 'moov_money',
        PaymentMethod.wave => 'wave',
      };
}

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.received:
        return 'Reçue';
      case OrderStatus.preparing:
        return 'En préparation';
      case OrderStatus.ready:
        return 'Prête';
      case OrderStatus.pickedUp:
        return 'Récupérée';
      case OrderStatus.cancelled:
        return 'Annulée';
    }
  }
}

class Order extends Equatable {
  final String id;
  final String number;
  final DateTime createdAt;
  final OrderStatus status;
  final List<CartItem> items;
  final TimeSlot slot;
  final int totalFcfa;
  final String customerName;
  final PaymentMethod paymentMethod;
  final bool paymentIsDemo;

  const Order({
    required this.id,
    required this.number,
    required this.createdAt,
    required this.status,
    required this.items,
    required this.slot,
    required this.totalFcfa,
    required this.customerName,
    this.paymentMethod = PaymentMethod.orangeMoney,
    this.paymentIsDemo = true,
  });

  bool get canCancel {
    if (status == OrderStatus.cancelled ||
        status == OrderStatus.pickedUp ||
        status == OrderStatus.ready) {
      return false;
    }
    final slotDate = slot.date?.toLocal();
    final startTime = slot.startTime;
    if (slotDate == null || startTime == null) return false;

    final match = RegExp(r'^([01]?\d|2[0-3])h([0-5]\d)$').firstMatch(startTime);
    if (match == null) return false;

    final slotStart = DateTime(
      slotDate.year,
      slotDate.month,
      slotDate.day,
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
    );
    final deadline = slotStart.subtract(const Duration(hours: 1));
    return !DateTime.now().isAfter(deadline);
  }

  Order copyWith({OrderStatus? status}) {
    return Order(
      id: id,
      number: number,
      createdAt: createdAt,
      status: status ?? this.status,
      items: items,
      slot: slot,
      totalFcfa: totalFcfa,
      customerName: customerName,
      paymentMethod: paymentMethod,
      paymentIsDemo: paymentIsDemo,
    );
  }

  @override
  List<Object?> get props => [
        id,
        number,
        createdAt,
        status,
        items,
        slot,
        totalFcfa,
        customerName,
        paymentMethod,
        paymentIsDemo,
      ];
}
