import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/entities/time_slot.dart';

class TimeSlotRemoteDataSource {
  final DioClient dioClient;

  TimeSlotRemoteDataSource({required this.dioClient});

  Dio get _dio => dioClient.dio;

  Future<List<TimeSlot>> getTimeSlots({DateTime? date}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (date != null) {
        queryParams['date'] = date.toIso8601String();
      }

      final response = await _dio.get(
        '/timeSlots',
        queryParameters: queryParams,
      );
      final list = response.data['data'] as List<dynamic>;

      return list.map((item) {
        final map = item as Map<String, dynamic>;
        final start = map['startTime'] as String? ?? '11h00';
        final end = map['endTime'] as String? ?? '12h00';
        final label = map['label'] as String? ?? '$start-$end';
        final capacity = (map['capacity'] as num?)?.toInt() ?? 30;
        final reserved = (map['reserved'] as num?)?.toInt() ?? 0;

        return TimeSlot(
          id: (map['_id'] ?? map['id'] ?? '').toString(),
          label: label,
          capacity: capacity,
          reserved: reserved,
          date: map['date'] == null
              ? null
              : DateTime.tryParse(map['date'].toString()),
          startTime: start,
        );
      }).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur lors du chargement des créneaux',
      );
    }
  }
}
