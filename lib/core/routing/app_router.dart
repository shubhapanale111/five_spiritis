import 'package:flutter/material.dart';
import '../constants/app_routes.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/login_request_sent_screen.dart';
import '../../features/auth/presentation/create_pin_screen.dart';
import '../../features/auth/presentation/enter_pin_screen.dart';
import '../../features/auth/presentation/selfie_capture_screen.dart';
import '../../features/auth/presentation/gps_verification_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/attendance/presentation/attendance_listing_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case AppRoutes.loginRequestSent:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(builder: (_) => LoginRequestSentScreen(args: args));
      case AppRoutes.createPin:
        return MaterialPageRoute(builder: (_) => const CreatePinScreen());
      case AppRoutes.enterPin:
        return MaterialPageRoute(builder: (_) => const EnterPinScreen());
      case AppRoutes.selfieCapture:
        return MaterialPageRoute(builder: (_) => const SelfieCaptureScreen());
      case AppRoutes.gpsVerification:
        return MaterialPageRoute(builder: (_) => const GpsVerificationScreen());
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case AppRoutes.attendanceListing:
        return MaterialPageRoute(builder: (_) => const AttendanceListingScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route ${settings.name} not found')),
          ),
        );
    }
  }
}
