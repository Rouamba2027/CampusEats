import 'package:bloc_test/bloc_test.dart';
import 'package:campuseats/features/auth/data/models/user_model.dart';
import 'package:campuseats/features/cart_and_slots/domain/entities/time_slot.dart';
import 'package:campuseats/features/staff/data/datasources/admin_remote_datasource.dart';
import 'package:campuseats/features/staff/presentation/bloc/admin_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminRemoteDataSource extends Mock implements AdminRemoteDataSource {}

void main() {
  late MockAdminRemoteDataSource remote;

  setUp(() {
    remote = MockAdminRemoteDataSource();
  });

  blocTest<AdminCubit, AdminState>(
    'loadAll emits loading then success',
    build: () {
      when(() => remote.getStats()).thenAnswer(
        (_) async => const AdminStats(
          todayOrdersCount: 1,
          todayRevenue: 2500,
          activeSlotsCount: 2,
          staffCount: 3,
        ),
      );
      when(() => remote.getMenus()).thenAnswer(
        (_) async => const [
          AdminMenu(
            id: 'm1',
            title: 'Menu',
            day: 'Lundi',
            date: DateTime(2026, 1, 1),
            isPublished: true,
            dishesCount: 2,
          ),
        ],
      );
      when(() => remote.getSlots()).thenAnswer(
        (_) async => const [
          TimeSlot(id: 's1', label: '12h00-13h00', capacity: 30, reserved: 0),
        ],
      );
      when(() => remote.getStaff()).thenAnswer((_) async => <UserModel>[]);
      return AdminCubit(remote);
    },
    act: (cubit) => cubit.loadAll(),
    expect: () => [
      isA<AdminState>().having((s) => s.status, 'status', AdminStatus.loading),
      isA<AdminState>()
          .having((s) => s.status, 'status', AdminStatus.success)
          .having((s) => s.menus.length, 'menus', 1),
    ],
  );
}
