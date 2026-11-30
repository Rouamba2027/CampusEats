import '../../../../core/config/app_config.dart';
import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../../menu/domain/entities/dish.dart';
import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.number,
    required super.createdAt,
    required super.status,
    required super.items,
    required super.slot,
    required super.totalFcfa,
    required super.customerName,
    required super.paymentMethod,
    required super.paymentIsDemo,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final id = (json['_id'] ?? json['id'] ?? '').toString();
    final number =
        json['number'] as String? ??
        (id.length >= 4
            ? '#${AppConfig.orderNumberPrefix}-${id.substring(id.length - 4).toUpperCase()}'
            : '#${AppConfig.orderNumberPrefix}-001');

    final createdAtStr = json['createdAt'] as String?;
    final createdAt =
        createdAtStr != null
            ? DateTime.tryParse(createdAtStr) ?? DateTime.now()
            : DateTime.now();

    final statusStr = json['status'] as String? ?? 'received';
    final status = switch (statusStr) {
      'preparing' => OrderStatus.preparing,
      'ready' => OrderStatus.ready,
      'collected' || 'pickedUp' => OrderStatus.pickedUp,
      'cancelled' => OrderStatus.cancelled,
      _ => OrderStatus.received,
    };

    final rawSlot = json['timeSlot'];
    TimeSlot slot;
    if (rawSlot is Map<String, dynamic>) {
      final start = rawSlot['startTime'] as String? ?? '11h00';
      final end = rawSlot['endTime'] as String? ?? '12h00';
      final label = rawSlot['label'] as String? ?? '$start-$end';
      final rawSlotDate = rawSlot['date'];
      slot = TimeSlot(
        id: (rawSlot['_id'] ?? rawSlot['id'] ?? '').toString(),
        label: label,
        capacity: (rawSlot['capacity'] as num?)?.toInt() ?? 30,
        reserved: (rawSlot['reserved'] as num?)?.toInt() ?? 0,
        date:
            rawSlotDate == null
                ? null
                : DateTime.tryParse(rawSlotDate.toString()),
        startTime: start,
      );
    } else {
      slot = const TimeSlot(
        id: 's1',
        label: '12h00-13h00',
        capacity: 30,
        reserved: 0,
      );
    }

    final rawItems = json['items'] as List<dynamic>? ?? [];
    final items =
        rawItems.map((it) {
          final itemMap = it as Map<String, dynamic>;
          final rawDish = itemMap['dish'];
          String dishId = '';
          String dishName = itemMap['name'] as String? ?? 'Plat';
          String imageUrl = '';
          String desc = '';

          if (rawDish is Map<String, dynamic>) {
            dishId = (rawDish['_id'] ?? rawDish['id'] ?? '').toString();
            dishName = rawDish['name'] as String? ?? dishName;
            imageUrl = AppConfig.resolveImageUrl(
              rawDish['imageUrl'] as String? ?? '',
            );
            desc = rawDish['description'] as String? ?? '';
          } else if (rawDish != null) {
            dishId = rawDish.toString();
          }

          final unitPrice = (itemMap['unitPrice'] as num?)?.toInt() ?? 0;
          final quantity = (itemMap['quantity'] as num?)?.toInt() ?? 1;

          final dish = Dish(
            id: dishId,
            name: dishName,
            description: desc,
            priceFcfa: unitPrice,
            imageUrl: imageUrl,
            day: '',
          );

          return CartItem(dish: dish, quantity: quantity);
        }).toList();

    final rawTotal = json['total'] ?? json['totalFcfa'] ?? 0;
    final totalFcfa =
        (rawTotal is num)
            ? rawTotal.toInt()
            : int.tryParse(rawTotal.toString()) ?? 0;

    String customerName = 'Étudiant';
    final rawStudent = json['student'];
    if (rawStudent is Map<String, dynamic>) {
      final fn = rawStudent['firstName'] as String? ?? '';
      final ln = rawStudent['lastName'] as String? ?? '';
      final name = '$fn $ln'.trim();
      if (name.isNotEmpty) customerName = name;
    } else if (json['customerName'] != null) {
      customerName = json['customerName'] as String;
    }

    final paymentMethod = switch (json['paymentMethod'] as String?) {
      'moov_money' => PaymentMethod.moovMoney,
      'wave' => PaymentMethod.wave,
      _ => PaymentMethod.orangeMoney,
    };

    return OrderModel(
      id: id,
      number: number,
      createdAt: createdAt,
      status: status,
      items: items,
      slot: slot,
      totalFcfa: totalFcfa,
      customerName: customerName,
      paymentMethod: paymentMethod,
      paymentIsDemo:
          json['paymentStatus'] == null || json['paymentStatus'] == 'demo_paid',
    );
  }
}
