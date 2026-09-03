import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/profile/bloc/profile_bloc.dart';
import '../constants/app_routes.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/login_request_sent_screen.dart';
import '../../features/auth/presentation/create_pin_screen.dart';
import '../../features/auth/presentation/enter_pin_screen.dart';
import '../../features/auth/presentation/selfie_capture_screen.dart';
import '../../features/auth/presentation/gps_verification_screen.dart';
import '../../features/auth/presentation/change_pin_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/attendance/presentation/attendance_listing_screen.dart';
import '../../features/attendance/presentation/attendance_history_screen.dart';
import '../../features/profile/presentation/profile_view_screen.dart';
import '../../features/profile/presentation/document_viewer_screen.dart';
import '../../features/profile/presentation/leaderboard_screen.dart';
import '../../features/profile/presentation/events_screen.dart';
import '../../features/profile/presentation/salary_details_screen.dart';
import '../../features/profile/presentation/welfare_screen.dart';
import '../../features/profile/presentation/notifications_screen.dart';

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
      case AppRoutes.attendanceHistory:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AttendanceHistoryScreen(
            date: args?['date'] as String? ?? '18 Aug 2026',
            checkIn: args?['in'] as String? ?? '09:02 AM',
            checkOut: args?['out'] as String? ?? '06:05 PM',
            hours: args?['hours'] as String? ?? '08h 03m',
            checkInImage: args?['checkInImage'] as String? ?? 'https://picsum.photos/seed/checkin/300/300',
            checkOutImage: args?['checkOutImage'] as String? ?? 'https://picsum.photos/seed/checkout/300/300',
          ),
        );
      case AppRoutes.changePin:
        return MaterialPageRoute(builder: (_) => const ChangePinScreen());
      case AppRoutes.profileView:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => ProfileBloc()..add(LoadProfile()),
            child: const ProfileViewScreen(),
          ),
        );
      case AppRoutes.leaderboard:
        return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
      case AppRoutes.eventsScreen:
        return MaterialPageRoute(builder: (_) => const EventsScreen());
      case AppRoutes.salaryDetails:
        return MaterialPageRoute(builder: (_) => const SalaryDetailsScreen());
      case AppRoutes.welfare:
        return MaterialPageRoute(builder: (_) => const WelfareScreen());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case AppRoutes.documentViewer:
        final docArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => DocumentViewerScreen(
            title: docArgs?['title'] as String? ?? 'Document',
            url: docArgs?['url'] as String? ?? 'https://picsum.photos/seed/doc/800/1200',
            isPdf: docArgs?['isPdf'] as bool? ?? false,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route ${settings.name} not found')),
          ),
        );
    }
  }
}
