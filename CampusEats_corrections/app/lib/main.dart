import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/cart_and_slots/data/datasources/time_slot_remote_datasource.dart';
import 'features/cart_and_slots/presentation/bloc/cart_cubit.dart';
import 'features/menu/data/datasources/menu_remote_datasource.dart';
import 'features/menu/data/repositories/menu_repository_impl.dart';
import 'features/menu/presentation/bloc/menu_cubit.dart';
import 'features/notifications/data/datasources/notification_service.dart';
import 'features/orders/data/datasources/orders_remote_datasource.dart';
import 'features/orders/data/repositories/orders_repository_impl.dart';
import 'features/orders/presentation/bloc/orders_cubit.dart';
import 'features/staff/data/datasources/admin_remote_datasource.dart';
import 'features/staff/presentation/bloc/admin_cubit.dart';
import 'features/staff/presentation/bloc/staff_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);

  const tokenStorage = TokenStorage();
  final dioClient = DioClient(tokenStorage: tokenStorage);
  final notificationService = NotificationService(dioClient: dioClient);

  final authRemoteDataSource = AuthRemoteDataSource(dioClient: dioClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    tokenStorage: tokenStorage,
    fcmTokenProvider: notificationService.getToken,
  );

  final menuRemoteDataSource = MenuRemoteDataSource(dioClient: dioClient);
  final menuRepository = MenuRepositoryImpl(menuRemoteDataSource);

  final ordersRemoteDataSource = OrdersRemoteDataSource(dioClient: dioClient);
  final ordersRepository = OrdersRepositoryImpl(
    remoteDataSource: ordersRemoteDataSource,
    tokenStorage: tokenStorage,
  );

  final timeSlotRemoteDataSource =
      TimeSlotRemoteDataSource(dioClient: dioClient);
  final adminRemoteDataSource = AdminRemoteDataSource(dioClient: dioClient);

  final authCubit = AuthCubit(authRepository);
  await authCubit.checkSession();

  final menuCubit = MenuCubit(menuRepository);
  final cartCubit = CartCubit(timeSlotRemoteDataSource);
  final ordersCubit = OrdersCubit(ordersRepository);
  final staffCubit = StaffCubit(ordersRepository);
  final adminCubit = AdminCubit(adminRemoteDataSource);

  if (authCubit.state.status == AuthStatus.authenticated) {
    final role = authCubit.state.user?.role.name;
    if (role == 'admin') {
      adminCubit.loadAll();
      staffCubit.load();
    } else if (role == 'staff') {
      staffCubit.load();
    } else {
      ordersCubit.loadOrders();
    }
  }

  await notificationService.initialize();

  // Le jeton de l'appareil est envoyé au serveur dès qu'un étudiant est connecté.
  void registerDeviceIfStudent(AuthState state) {
    if (state.status == AuthStatus.authenticated &&
        state.user?.role.name == 'student') {
      notificationService.registerDeviceToken();
    }
  }

  registerDeviceIfStudent(authCubit.state);
  authCubit.stream.listen(registerDeviceIfStudent);

  runApp(CampusEatsApp(
    authCubit: authCubit,
    menuCubit: menuCubit,
    cartCubit: cartCubit,
    ordersCubit: ordersCubit,
    staffCubit: staffCubit,
    adminCubit: adminCubit,
    menuRepository: menuRepository,
    notificationService: notificationService,
  ));
}
