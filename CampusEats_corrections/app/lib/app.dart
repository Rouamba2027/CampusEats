import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/cart_and_slots/presentation/bloc/cart_cubit.dart';
import 'features/menu/domain/repositories/menu_repository.dart';
import 'features/notifications/data/datasources/notification_service.dart';
import 'features/menu/presentation/bloc/menu_cubit.dart';
import 'features/orders/presentation/bloc/orders_cubit.dart';
import 'features/staff/presentation/bloc/admin_cubit.dart';
import 'features/staff/presentation/bloc/staff_cubit.dart';

class CampusEatsApp extends StatelessWidget {
  final AuthCubit authCubit;
  final MenuCubit menuCubit;
  final CartCubit cartCubit;
  final OrdersCubit ordersCubit;
  final StaffCubit staffCubit;
  final AdminCubit adminCubit;
  final MenuRepository menuRepository;
  final NotificationService? notificationService;

  const CampusEatsApp({
    super.key,
    required this.authCubit,
    required this.menuCubit,
    required this.cartCubit,
    required this.ordersCubit,
    required this.staffCubit,
    required this.adminCubit,
    required this.menuRepository,
    this.notificationService,
  });

  @override
  Widget build(BuildContext context) {
    final router = createRouter(authCubit: authCubit, menuRepository: menuRepository);
    notificationService?.bindNavigation(
      openOrder: (orderId) => router.go('/orders/$orderId'),
      reloadOrders: ordersCubit.loadOrders,
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: menuCubit),
        BlocProvider.value(value: cartCubit),
        BlocProvider.value(value: ordersCubit),
        BlocProvider.value(value: staffCubit),
        BlocProvider.value(value: adminCubit),
      ],
      child: MaterialApp.router(
        title: 'CampusEats',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }
}
