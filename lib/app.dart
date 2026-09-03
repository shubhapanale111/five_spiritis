import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'core/constants/app_routes.dart';
import 'core/utils/sdp.dart';

class FiveSpiritsApp extends StatelessWidget {
  const FiveSpiritsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Five Spirits',
      theme: AppTheme.light,
      initialRoute: AppRoutes.welcome,
      onGenerateRoute: AppRouter.onGenerateRoute,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        SDP.init(context);
        return child!;
      },
    );
  }
}
