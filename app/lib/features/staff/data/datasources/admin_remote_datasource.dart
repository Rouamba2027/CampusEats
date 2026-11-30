import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';

class AdminDish {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final int priceFcfa;
  final bool isAvailable;

  const AdminDish({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.priceFcfa,
    required this.isAvailable,
  });

  factory AdminDish.fromJson(Map<String, dynamic> json) => AdminDish(
    id: (json['_id'] ?? json['id'] ?? '').toString(),
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    category: json['category'] as String? ?? 'Plats',
    imageUrl: AppConfig.resolveImageUrl(json['imageUrl'] as String? ?? ''),
    priceFcfa:
        (json['price'] as num?)?.toInt() ??
        (json['priceFcfa'] as num?)?.toInt() ??
        0,
    isAvailable: json['isAvailable'] as bool? ?? true,
  );
}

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

class AdminSettings {
  final String restaurantName, address, phone, openingTime, closingTime;
  final bool notificationsEnabled, cashPaymentEnabled;
  const AdminSettings({
    required this.restaurantName,
    required this.address,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
    required this.notificationsEnabled,
    required this.cashPaymentEnabled,
  });
  factory AdminSettings.fromJson(Map<String, dynamic> json) => AdminSettings(
    restaurantName: json['restaurantName'] as String? ?? 'CampusEats',
    address: json['address'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    openingTime: json['openingTime'] as String? ?? '11:00',
    closingTime: json['closingTime'] as String? ?? '14:00',
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    cashPaymentEnabled: json['cashPaymentEnabled'] as bool? ?? true,
  );
  Map<String, dynamic> toJson() => {
    'restaurantName': restaurantName,
    'address': address,
    'phone': phone,
    'openingTime': openingTime,
    'closingTime': closingTime,
    'notificationsEnabled': notificationsEnabled,
    'cashPaymentEnabled': cashPaymentEnabled,
  };
}

class AdminMenu {
  final String id;
  final String title;
  final String day;
  final DateTime date;
  final bool isPublished;
  final int dishesCount;

  const AdminMenu({
    required this.id,
    required this.title,
    required this.day,
    required this.date,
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

  Future<AdminSettings> getSettings() async {
    try {
      final response = await _dio.get('/admin/settings');
      return AdminSettings.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur de chargement des paramètres',
      );
    }
  }

  Future<AdminSettings> updateSettings(Map<String, dynamic> values) async {
    try {
      final response = await _dio.patch('/admin/settings', data: values);
      return AdminSettings.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            'Erreur d’enregistrement des paramètres',
      );
    }
  }

  Future<List<AdminMenu>> getMenus() async {
    try {
      final response = await _dio.get('/admin/menus');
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
        menuDate ??= DateTime.now();
        String day = '';
        day = _frenchDays[menuDate.weekday - 1];

        return AdminMenu(
          id: id,
          title: title,
          day: day,
          date: menuDate,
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

  Future<void> createMenu({
    required String title,
    required DateTime date,
    required String description,
    required List<String> dishIds,
    required bool isPublished,
  }) async {
    try {
      await _dio.post(
        '/menus',
        data: {
          'title': title,
          'date': date.toIso8601String(),
          'description': description,
          'dishes': dishIds,
          'isPublished': isPublished,
        },
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? e.message ?? 'Erreur création menu',
      );
    }
  }

  Future<List<AdminDish>> getDishes() async {
    try {
      final response = await _dio.get('/admin/dishes');
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((item) => AdminDish.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur chargement plats',
      );
    }
  }

  Future<AdminDish> saveDish({
    String? id,
    required String name,
    required String description,
    required String category,
    required String imageUrl,
    required int priceFcfa,
    required bool isAvailable,
    Uint8List? imageBytes,
    String? imageMimeType,
  }) async {
    try {
      var resolvedImageUrl = imageUrl;
      if (imageBytes != null) {
        final upload = await _dio.post(
          '/dishes/upload',
          data: imageBytes,
          options: Options(contentType: imageMimeType ?? 'image/jpeg'),
        );
        resolvedImageUrl =
            upload.data['data']['imageUrl'] as String? ?? imageUrl;
      }
      final data = {
        'name': name,
        'description': description,
        'category': category,
        'imageUrl': resolvedImageUrl,
        'price': priceFcfa,
        'isAvailable': isAvailable,
      };
      final response =
          id == null
              ? await _dio.post('/dishes', data: data)
              : await _dio.patch('/dishes/$id', data: data);
      return AdminDish.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Erreur enregistrement plat',
      );
    }
  }

  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get('/admin/users');
      final list = response.data['data'] as List<dynamic>;
      return list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur chargement utilisateurs',
      );
    }
  }

  Future<UserModel> setUserActive(String userId, bool isActive) async {
    try {
      final response = await _dio.patch(
        '/admin/users/$userId/active',
        data: {'is_active': isActive},
      );
      return UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ?? 'Erreur de mise à jour du compte',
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
          date:
              map['date'] == null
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
        date:
            map['date'] == null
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
