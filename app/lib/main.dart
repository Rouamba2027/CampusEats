import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_mock_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/cart_and_slots/presentation/bloc/cart_cubit.dart';
import 'features/menu/data/datasources/menu_mock_datasource.dart';
import 'features/menu/data/repositories/menu_repository_impl.dart';
import 'features/menu/presentation/bloc/menu_cubit.dart';
import 'features/notifications/data/datasources/notification_service.dart';
import 'features/orders/data/datasources/orders_mock_datasource.dart';
import 'features/orders/data/repositories/orders_repository_impl.dart';
import 'features/orders/presentation/bloc/orders_cubit.dart';
import 'features/staff/presentation/bloc/staff_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);

  const tokenStorage = TokenStorage();
  final authRepository = AuthRepositoryImpl(dataSource: AuthMockDataSource(), tokenStorage: tokenStorage);
  final menuRepository = MenuRepositoryImpl(MenuMockDataSource());
  final ordersRepository = OrdersRepositoryImpl(OrdersMockDataSource());

  final authCubit = AuthCubit(authRepository);
  await authCubit.checkSession();
  final menuCubit = MenuCubit(menuRepository)..loadWeeklyMenu();
  final cartCubit = CartCubit();
  final ordersCubit = OrdersCubit(ordersRepository)..loadOrders();
  final staffCubit = StaffCubit(ordersRepository)..load();

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(CampusEatsApp(
    authCubit: authCubit,
    menuCubit: menuCubit,
    cartCubit: cartCubit,
    ordersCubit: ordersCubit,
    staffCubit: staffCubit,
    menuRepository: menuRepository,
  ));
}
