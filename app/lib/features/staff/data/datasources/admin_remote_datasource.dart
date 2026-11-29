import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';

class AdminStats {
  final int todayOrdersCount;
  final int todayRevenue;
  final int activeSlotsCount;
  final int staffCount;

  const AdminStats({
    required this.todayOrdersCount,
    required this.todayRevenue,
    required this.activeSlotsCount,
    required this.staffCount,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      todayOrdersCount: (json['todayOrdersCount'] as num?)?.toInt() ?? 0,
      todayRevenue: (json['todayRevenue'] as num?)?.toInt() ?? 0,
      activeSlotsCount: (json['activeSlotsCount'] as num?)?.toInt() ?? 0,
      staffCount: (json['staffCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminMenu {
  final String id;
  final String title;
  final String day;
  final bool isPublished;
  final int dishesCount;

  const AdminMenu({
    required this.id,
    required this.title,
    required this.day,
    required this.isPublished,
    required this.dishesCount,
  });
}

class AdminRemoteDataSource {
  final DioClient dioClient;

  AdminRemoteDataSource({required this.dioClient});

  Dio get _dio => dioClient.dio;

  static const List<String> _frenchDays = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  Future<AdminStats> getStats() async {
    try {
      final response = await _dio.get('/admin/stats');
      final data = response.data['data'] as Map<String, dynamic>;
      return AdminStats.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur chargement statistiques',
      );
    }
  }

  Future<List<AdminMenu>> getMenus() async {
    try {
      final response = await _dio.get(
        '/menus',
        queryParameters: {'all': 'true'},
      );
      final list = response.data['data'] as List<dynamic>;

      return list.map((item) {
        final map = item as Map<String, dynamic>;
        final id = (map['_id'] ?? map['id'] ?? '').toString();
        final title = map['title'] as String? ?? 'Menu';
        final isPublished = map['isPublished'] as bool? ?? false;
        final dishes = map['dishes'] as List<dynamic>? ?? [];

        DateTime? menuDate;
        if (map['date'] != null) {
          menuDate = DateTime.tryParse(map['date'].toString());
        }
        String day = '';
        if (menuDate != null) {
          day = _frenchDays[menuDate.weekday - 1];
        } else {
          day = _frenchDays.firstWhere(
            (d) => title.toLowerCase().contains(d.toLowerCase()),
            orElse: () => 'Lundi',
          );
        }

        return AdminMenu(
          id: id,
          title: title,
          day: day,
          isPublished: isPublished,
          dishesCount: dishes.length,
        );
      }).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur chargement menus',
      );
    }
  }

  Future<void> toggleMenuPublish(String menuId) async {
    try {
      await _dio.patch('/menus/$menuId/publish');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur publication menu',
      );
    }
  }

  Future<List<TimeSlot>> getSlots() async {
    try {
      final response = await _dio.get('/timeSlots');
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
        e.response?.data?['message'] ?? 'Erreur chargement créneaux',
      );
    }
  }

  Future<TimeSlot> createSlot({
    required String startTime,
    required String endTime,
    required int capacity,
    DateTime? date,
  }) async {
    try {
      final response = await _dio.post(
        '/timeSlots',
        data: {
          'startTime': startTime,
          'endTime': endTime,
          'capacity': capacity,
          'date': (date ?? DateTime.now()).toIso8601String(),
        },
      );
      final map = response.data['data'] as Map<String, dynamic>;
      final start = map['startTime'] as String? ?? startTime;
      final end = map['endTime'] as String? ?? endTime;

      return TimeSlot(
        id: (map['_id'] ?? map['id'] ?? '').toString(),
        label: '$start-$end',
        capacity: (map['capacity'] as num?)?.toInt() ?? capacity,
        reserved: (map['reserved'] as num?)?.toInt() ?? 0,
        date: map['date'] == null
            ? null
            : DateTime.tryParse(map['date'].toString()),
        startTime: map['startTime'] as String? ?? startTime,
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur création créneau',
      );
    }
  }

  Future<void> closeSlot(String slotId) async {
    try {
      await _dio.patch('/timeSlots/$slotId/close');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur fermeture créneau',
      );
    }
  }

  Future<List<UserModel>> getStaff() async {
    try {
      final response = await _dio.get('/admin/staff');
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur chargement personnel',
      );
    }
  }

  Future<UserModel> addStaff({
    required String fullName,
    required String identifier,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        '/admin/staff',
        data: {
          'fullName': fullName,
          'identifier': identifier,
          'email': email,
          'password': password,
          'role': role,
        },
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur ajout membre personnel',
      );
    }
  }
}
