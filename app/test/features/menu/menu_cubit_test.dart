import 'package:bloc_test/bloc_test.dart';
import 'package:campuseats/features/menu/domain/entities/menu.dart';
import 'package:campuseats/features/menu/domain/repositories/menu_repository.dart';
import 'package:campuseats/features/menu/presentation/bloc/menu_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMenuRepository extends Mock implements MenuRepository {}

void main() {
  late MockMenuRepository repository;
  const menu = Menu(
    day: 'Lundi',
    dishes: [],
    isToday: true,
  );

  setUp(() {
    repository = MockMenuRepository();
  });

  blocTest<MenuCubit, MenuState>(
    'loadWeeklyMenu emits loading then success',
    build: () {
      when(() => repository.getWeeklyMenu()).thenAnswer((_) async => [menu]);
      return MenuCubit(repository);
    },
    act: (cubit) => cubit.loadWeeklyMenu(),
    expect: () => [
      isA<MenuState>().having((s) => s.status, 'status', MenuStatus.loading),
      isA<MenuState>()
          .having((s) => s.status, 'status', MenuStatus.success)
          .having((s) => s.menus.length, 'menus', 1),
    ],
  );

  blocTest<MenuCubit, MenuState>(
    'loadWeeklyMenu emits loading then error on failure',
    build: () {
      when(() => repository.getWeeklyMenu()).thenThrow(Exception('boom'));
      return MenuCubit(repository);
    },
    act: (cubit) => cubit.loadWeeklyMenu(),
    expect: () => [
      isA<MenuState>().having((s) => s.status, 'status', MenuStatus.loading),
      isA<MenuState>().having((s) => s.status, 'status', MenuStatus.error),
    ],
  );
}
