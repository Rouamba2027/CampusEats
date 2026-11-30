import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/features/orders/data/models/order_model.dart';
import 'package:campuseats/features/orders/domain/entities/order.dart';

void main() {
  group('OrderModel', () {
    test('fromJson parses backend order and maps status and slot', () {
      final json = {
        '_id': '6747567890abcdef12345678',
        'student': {'firstName': 'Amina', 'lastName': 'Diallo'},
        'items': [
          {
            'dish': {'_id': 'dish_1', 'name': 'Poulet Yassa'},
            'name': 'Poulet Yassa',
            'unitPrice': 2500,
            'quantity': 2,
          },
        ],
        'total': 5000,
        'timeSlot': {
          '_id': 'slot_1',
          'startTime': '11h00',
          'endTime': '12h00',
          'capacity': 30,
          'reserved': 5,
        },
        'status': 'received',
        'createdAt': '2026-11-27T12:00:00.000Z',
      };

      final order = OrderModel.fromJson(json);

      expect(order.id, '6747567890abcdef12345678');
      expect(order.customerName, 'Amina Diallo');
      expect(order.totalFcfa, 5000);
      expect(order.status, OrderStatus.received);
      expect(order.items.length, 1);
      expect(order.items.first.quantity, 2);
      expect(order.slot.label, '11h00-12h00');
    });

    test(
      'uses the slot date to determine if cancellation is still allowed',
      () {
        final order = OrderModel.fromJson(const {
          '_id': '6747567890abcdef12345678',
          'createdAt': '2020-01-01T10:00:00.000Z',
          'timeSlot': {
            '_id': 'slot_1',
            'date': '2099-04-12T00:00:00.000Z',
            'startTime': '11h00',
            'endTime': '12h00',
            'capacity': 30,
            'reserved': 5,
          },
          'status': 'received',
        });

        expect(order.slot.date, DateTime.parse('2099-04-12T00:00:00.000Z'));
        expect(order.canCancel, isTrue);
      },
    );

    test('does not allow cancellation when the slot date is unavailable', () {
      final order = OrderModel.fromJson(const {
        '_id': '6747567890abcdef12345678',
        'createdAt': '2099-04-12T10:00:00.000Z',
        'timeSlot': {
          '_id': 'slot_1',
          'startTime': '11h00',
          'endTime': '12h00',
          'capacity': 30,
          'reserved': 5,
        },
        'status': 'received',
      });

      expect(order.canCancel, isFalse);
    });

    test('maps backend collected status to pickedUp', () {
      final order = OrderModel.fromJson(const {
        '_id': '6747567890abcdef12345678',
        'status': 'collected',
      });
      expect(order.status, OrderStatus.pickedUp);
    });
  });
}
