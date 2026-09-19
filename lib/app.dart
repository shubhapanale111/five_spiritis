import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'core/constants/app_routes.dart';
import 'core/utils/sdp.dart';
import 'core/constants/app_strings.dart';
import 'core/blocs/notification_badge_cubit.dart';
import 'features/profile/bloc/announcements_cubit.dart';
import 'features/profile/bloc/notifications_cubit.dart';
import 'features/dashboard/bloc/dashboard_cubit.dart';
import 'features/profile/bloc/events_cubit.dart';
import 'features/profile/bloc/profile_bloc.dart';
import 'features/sales/bloc/sale_cart_bloc.dart';

class FiveSpiritsApp extends StatelessWidget {
  static final navigatorKey = GlobalKey<NavigatorState>();

  const FiveSpiritsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProfileBloc()..add(LoadProfile())),
        BlocProvider(create: (_) => SaleCartBloc()),
        BlocProvider(create: (_) => NotificationBadgeCubit()),
        BlocProvider(create: (_) => EventsCubit()..loadEvents()),
        BlocProvider(create: (_) => AnnouncementsCubit()..loadAnnouncements()),
        BlocProvider(create: (_) => NotificationsCubit()),
        BlocProvider(create: (_) => DashboardCubit()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: AppStrings.appName,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          SDP.init(context);
          return child!;
        },
      ),
    );
  }
}
