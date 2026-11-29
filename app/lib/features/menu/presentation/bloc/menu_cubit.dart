import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/menu.dart';
import '../../domain/repositories/menu_repository.dart';

part 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  final MenuRepository repository;

  MenuCubit(this.repository) : super(const MenuState());

  Future<void> loadWeeklyMenu() async {
    emit(state.copyWith(status: MenuStatus.loading));
    try {
      final menus = await repository.getWeeklyMenu();
      final todayIndex = menus.indexWhere((m) => m.isToday);
      emit(
        state.copyWith(
          status: menus.isEmpty ? MenuStatus.empty : MenuStatus.success,
          menus: menus,
          selectedDayIndex: todayIndex >= 0 ? todayIndex : 0,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MenuStatus.error,
          errorMessage: 'Impossible de charger le menu.',
        ),
      );
    }
  }

  void selectDay(int index) {
    emit(state.copyWith(selectedDayIndex: index));
  }

  Future<void> toggleFavorite(String dishId) async {
    await repository.toggleFavorite(dishId);
    await loadWeeklyMenu();
  }
}
