import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../cart_and_slots/domain/entities/time_slot.dart';
import '../../data/datasources/admin_remote_datasource.dart';

enum AdminStatus { initial, loading, success, error }

class AdminState extends Equatable {
  final AdminStatus status;
  final AdminStats? stats;
  final List<AdminMenu> menus;
  final List<AdminDish> dishes;
  final List<TimeSlot> slots;
  final List<UserModel> staff;
  final String? errorMessage;

  const AdminState({
    this.status = AdminStatus.initial,
    this.stats,
    this.menus = const [],
    this.dishes = const [],
    this.slots = const [],
    this.staff = const [],
    this.errorMessage,
  });

  AdminState copyWith({
    AdminStatus? status,
    AdminStats? stats,
    List<AdminMenu>? menus,
    List<AdminDish>? dishes,
    List<TimeSlot>? slots,
    List<UserModel>? staff,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      menus: menus ?? this.menus,
      dishes: dishes ?? this.dishes,
      slots: slots ?? this.slots,
      staff: staff ?? this.staff,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    stats,
    menus,
    dishes,
    slots,
    staff,
    errorMessage,
  ];
}

class AdminCubit extends Cubit<AdminState> {
  final AdminRemoteDataSource remoteDataSource;

  AdminCubit(this.remoteDataSource) : super(const AdminState());

  Future<void> loadAll() async {
    emit(state.copyWith(status: AdminStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        remoteDataSource.getStats(),
        remoteDataSource.getMenus(),
        remoteDataSource.getSlots(),
        remoteDataSource.getUsers(),
        remoteDataSource.getDishes(),
      ]);

      emit(
        state.copyWith(
          status: AdminStatus.success,
          stats: results[0] as AdminStats,
          menus: results[1] as List<AdminMenu>,
          slots: results[2] as List<TimeSlot>,
          staff: results[3] as List<UserModel>,
          dishes: results[4] as List<AdminDish>,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AdminStatus.error,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<bool> saveDish({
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
      await remoteDataSource.saveDish(
        id: id,
        name: name,
        description: description,
        category: category,
        imageUrl: imageUrl,
        priceFcfa: priceFcfa,
        isAvailable: isAvailable,
        imageBytes: imageBytes,
        imageMimeType: imageMimeType,
      );
      emit(state.copyWith(dishes: await remoteDataSource.getDishes()));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return false;
    }
  }

  Future<void> setUserActive(String userId, bool isActive) async {
    try {
      await remoteDataSource.setUserActive(userId, isActive);
      emit(state.copyWith(staff: await remoteDataSource.getUsers()));
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> togglePublish(String menuId) async {
    try {
      await remoteDataSource.toggleMenuPublish(menuId);
      final menus = await remoteDataSource.getMenus();
      emit(state.copyWith(menus: menus));
    } catch (e) {
      emit(
        state.copyWith(errorMessage: 'Impossible de modifier la publication'),
      );
    }
  }

  Future<bool> createMenu({
    required String title,
    required DateTime date,
    required String description,
    required List<String> dishIds,
    required bool isPublished,
  }) async {
    try {
      await remoteDataSource.createMenu(
        title: title,
        date: date,
        description: description,
        dishIds: dishIds,
        isPublished: isPublished,
      );
      emit(state.copyWith(menus: await remoteDataSource.getMenus()));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return false;
    }
  }

  Future<void> createSlot({
    required String startTime,
    required String endTime,
    required int capacity,
  }) async {
    try {
      await remoteDataSource.createSlot(
        startTime: startTime,
        endTime: endTime,
        capacity: capacity,
      );
      final slots = await remoteDataSource.getSlots();
      final stats = await remoteDataSource.getStats();
      emit(state.copyWith(slots: slots, stats: stats));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Impossible de créer le créneau'));
    }
  }

  Future<void> closeSlot(String slotId) async {
    try {
      await remoteDataSource.closeSlot(slotId);
      final slots = await remoteDataSource.getSlots();
      final stats = await remoteDataSource.getStats();
      emit(state.copyWith(slots: slots, stats: stats));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Impossible de fermer le créneau'));
    }
  }

  Future<bool> addStaff({
    required String fullName,
    required String identifier,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      await remoteDataSource.addStaff(
        fullName: fullName,
        identifier: identifier,
        email: email,
        password: password,
        role: role,
      );
      final staff = await remoteDataSource.getUsers();
      final stats = await remoteDataSource.getStats();
      emit(state.copyWith(staff: staff, stats: stats));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
      return false;
    }
  }
}
