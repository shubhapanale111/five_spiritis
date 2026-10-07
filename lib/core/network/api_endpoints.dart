/// Single source for endpoint paths — blocs/screens/repositories never inline
/// a route string. Matches docs/FiveSpirit-OpenAPI.yml (no version prefix).
abstract final class ApiEndpoints {
  static const String sendOtp = '/auth/employee/request-otp';
  static const String verifyOtp = '/auth/employee/verify-otp';
  static const String pinCreate = '/auth/employee/pin/create';
  static const String pinVerify = '/auth/employee/pin/verify';
  static const String pinChange = '/auth/employee/pin/change';
  static const String logout = '/auth/logout';
  static const String fcmToken = '/notifications/fcm-token';
  static const String myNotifications = '/notifications/my';
  static String notificationById(String id) => '/notifications/$id';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String checkIn = '/attendances/check-in';
  static const String checkOut = '/attendances/check-out';
  static const String todayAttendance = '/attendance/today';
  static const String userMe = '/users/me';
  static const String liveLocation = '/users/me/live-location';
  static const String userDashboard = '/users/dashboard';
  static const String myTasks = '/tasks/my';
  static const String checkoutPendingTasks = '/tasks/checkout-pending';
  static const String events = '/events';
  static const String announcements = '/announcements';
  static const String welfares = '/welfares';
  static const String upload = '/upload';
  static const String attendancesHistory = '/attendances/history';
  static const String profileMe = '/profile/me';
  static const String products = '/products';
  static const String sales = '/sales';
  static const String mySales = '/sales/my';
  static const String leaderboard = '/sales/leaderboard';
  static const String salaryRequests = '/salary-requests';
  static String salaryRequestsMy() => '/salary-requests/my';
  static String salaryRequestById(String id) => '/salary-requests/$id';
  static String cancelSalaryRequest(String id) => '/salary-requests/$id/cancel';

  static const String salarySlips = '/employees/my/salary-slips';
}
