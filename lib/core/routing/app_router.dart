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
import '../../features/sales/presentation/search_product_screen.dart';
import '../../features/sales/presentation/scan_barcode_screen.dart';
import '../../features/sales/presentation/product_sales_entry_screen.dart';
import '../../features/finance/presentation/advance_form_screen.dart';
import '../../features/finance/presentation/advance_status_screen.dart';
import '../../features/finance/presentation/loan_step1_screen.dart';
import '../../features/finance/presentation/loan_step2_screen.dart';
import '../../features/finance/presentation/loan_status_screen.dart';
import '../../features/finance/presentation/my_requests_screen.dart';
import '../../features/tasks/models/task_models.dart';
import '../../features/tasks/presentation/task_details_screen.dart';
import '../../features/tasks/presentation/submit_completion_screen.dart';
import '../../features/tasks/presentation/uploaded_file_preview_screen.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case AppRoutes.loginRequestSent:
        final args = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          builder: (_) => LoginRequestSentScreen(args: args),
        );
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
        return MaterialPageRoute(
          builder: (_) => const AttendanceListingScreen(),
        );
      case AppRoutes.attendanceHistory:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AttendanceHistoryScreen(
            date: args?['date'] as String? ?? '18 Aug 2026',
            checkIn: args?['in'] as String? ?? '09:02 AM',
            checkOut: args?['out'] as String? ?? '06:05 PM',
            hours: args?['hours'] as String? ?? '08h 03m',
            checkInImage:
                args?['checkInImage'] as String? ??
                'https://picsum.photos/seed/checkin/300/300',
            checkOutImage:
                args?['checkOutImage'] as String? ??
                'https://picsum.photos/seed/checkout/300/300',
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
      case AppRoutes.advanceForm:
        return MaterialPageRoute(builder: (_) => const AdvanceFormScreen());
      case AppRoutes.loanStep1:
        return MaterialPageRoute(builder: (_) => const LoanStep1Screen());
      case AppRoutes.loanStep2:
        final loanArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => LoanStep2Screen(
            amount: loanArgs?['amount'] as String? ?? '20,000',
            period: loanArgs?['period'] as String? ?? '4 Months',
          ),
        );
      case AppRoutes.advanceStatus:
        final advArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AdvanceStatusScreen(
            requestId: advArgs?['id'] as String? ?? '#526',
          ),
        );
      case AppRoutes.loanStatus:
        final loanStatusArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => LoanStatusScreen(
            requestId: loanStatusArgs?['id'] as String? ?? '#527',
          ),
        );
      case AppRoutes.myRequests:
        return MaterialPageRoute(builder: (_) => myRequestsRoute());
      case AppRoutes.welfare:
        return MaterialPageRoute(builder: (_) => const WelfareScreen());
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case AppRoutes.searchProduct:
        final q = settings.arguments as String?;
        return MaterialPageRoute(builder: (_) => SearchProductScreen(initialQuery: q));
      case AppRoutes.scanBarcode:
        return MaterialPageRoute(builder: (_) => const ScanBarcodeScreen());
      case AppRoutes.productSalesEntry:
        return MaterialPageRoute(
          builder: (_) => const ProductSalesEntryScreen(),
        );
      case AppRoutes.taskDetails:
        final taskArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) =>
              TaskDetailsScreen(taskId: taskArgs?['taskId'] as String? ?? ''),
        );
      case AppRoutes.submitCompletion:
        final submitArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => SubmitCompletionScreen(
            taskId: submitArgs?['taskId'] as String? ?? '',
          ),
        );
      case AppRoutes.uploadedFilePreview:
        final previewArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => UploadedFilePreviewScreen(
            taskTitle: previewArgs?['taskTitle'] as String? ?? 'Task Details',
            taskDate: previewArgs?['taskDate'] as String? ?? '',
            media: previewArgs?['media'] as List<TaskMedia>? ?? const [],
            initialIndex: previewArgs?['initialIndex'] as int? ?? 0,
          ),
        );
      case AppRoutes.documentViewer:
        final docArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => DocumentViewerScreen(
            title: docArgs?['title'] as String? ?? 'Document',
            url:
                docArgs?['url'] as String? ??
                'https://picsum.photos/seed/doc/800/1200',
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
