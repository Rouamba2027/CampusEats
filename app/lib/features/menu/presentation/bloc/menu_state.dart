part of 'menu_cubit.dart';

enum MenuStatus { initial, loading, success, empty, error }

class MenuState extends Equatable {
  final MenuStatus status;
  final List<Menu> menus;
  final int selectedDayIndex;
  final String? errorMessage;

  const MenuState({
    this.status = MenuStatus.initial,
    this.menus = const [],
    this.selectedDayIndex = 0,
    this.errorMessage,
  });

  MenuState copyWith({
    MenuStatus? status,
    List<Menu>? menus,
    int? selectedDayIndex,
    String? errorMessage,
  }) {
    return MenuState(
      status: status ?? this.status,
      menus: menus ?? this.menus,
      selectedDayIndex: selectedDayIndex ?? this.selectedDayIndex,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, menus, selectedDayIndex, errorMessage];
}
