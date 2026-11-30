import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../cart_and_slots/domain/entities/cart_item.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../domain/entities/order.dart';
import '../models/order_model.dart';

class OrdersRemoteDataSource {
  final DioClient dioClient;

  OrdersRemoteDataSource({required this.dioClient});

  Dio get _dio => dioClient.dio;

  Future<List<Order>> getStudentOrders() async {
    try {
      final response = await _dio.get('/orders/mine');
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors du chargement de vos commandes',
      );
    }
  }

  Future<List<Order>> getStaffOrders({String? status}) async {
    try {
      final query = status != null ? {'status': status} : null;
      final response = await _dio.get(
        '/orders/staffList',
        queryParameters: query,
      );
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors du chargement des commandes staff',
      );
    }
  }

  Future<Order> placeOrder({
    required List<CartItem> items,
    required TimeSlot slot,
    required int totalFcfa,
    required PaymentMethod paymentMethod,
  }) async {
    try {
      final payload = {
        'timeSlotId': slot.id,
        'paymentMethod': paymentMethod.apiValue,
        'items': items
            .map((i) => {'dishId': i.dish.id, 'quantity': i.quantity})
            .toList(),
      };

      final response = await _dio.post('/orders', data: payload);
      final data = response.data['data'] as Map<String, dynamic>;
      return OrderModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors de la création de la commande',
      );
    }
  }

  Future<Order> cancelOrder(String orderId) async {
    try {
      final response = await _dio.patch('/orders/$orderId/cancel');
      final data = response.data['data'] as Map<String, dynamic>;
      return OrderModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors de l\'annulation de la commande',
      );
    }
  }

  Future<Order> updateStatus(String orderId, OrderStatus status) async {
    try {
      final statusStr = switch (status) {
        OrderStatus.received => 'received',
        OrderStatus.preparing => 'preparing',
        OrderStatus.ready => 'ready',
        OrderStatus.pickedUp => 'collected',
        OrderStatus.cancelled => 'cancelled',
      };

      final response = await _dio.patch(
        '/orders/$orderId/status',
        data: {'status': statusStr},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return OrderModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors de la mise à jour du statut',
      );
    }
  }
}
