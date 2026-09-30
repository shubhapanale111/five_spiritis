import '../../core/base/json_source.dart';
import '../../core/managers/date_time_manager.dart';

class LeaderboardData {
  final String id;
  final String employeeName;
  final int totalUnitsSold;
  final int totalAmount;
  final int saleCount;
  final int position;

  const LeaderboardData({
    required this.id,
    required this.employeeName,
    required this.totalUnitsSold,
    required this.totalAmount,
    required this.saleCount,
    required this.position,
  });

  factory LeaderboardData.fromJson(JsonSource json) {
    return LeaderboardData(
      id: json.string('_id'),
      employeeName: json.string('employeeName'),
      totalUnitsSold: json.integer('totalUnitsSold'),
      totalAmount: json.integer('totalAmount'),
      saleCount: json.integer('saleCount'),
      position: json.integer('position'),
    );
  }
}

class DashboardModel {
  final int totalTasks;
  final int overdueTasks;
  final int dueTodayTasks;
  final int incentiveAmount;
  final int notificationCount;
  final String? checkInTime;
  final String? checkOutTime;
  final String? hoursWorked;
  final LeaderboardData? leaderboard;
  final int selfPosition;

  const DashboardModel({
    this.totalTasks = 0,
    this.overdueTasks = 0,
    this.dueTodayTasks = 0,
    this.incentiveAmount = 0,
    this.notificationCount = 0,
    this.checkInTime,
    this.checkOutTime,
    this.hoursWorked,
    this.leaderboard,
    this.selfPosition = 0,
  });

  factory DashboardModel.fromJson(JsonSource json) {
    int readInt(String key, String alternate) =>
        json.integer(key, json.integer(alternate));

    final attendance = json.object('attendance') ?? const JsonSource({});
    final rawCheckIn =
        json.stringOrNull('checkInTime') ??
        attendance.stringOrNull('checkInTime');
    final rawCheckOut =
        json.stringOrNull('checkOutTime') ??
        attendance.stringOrNull('checkOutTime');

    final formattedCheckIn =
        rawCheckIn != null && rawCheckIn.isNotEmpty && rawCheckIn != '--'
            ? DateTimeManager.instance.formatToIstTime(rawCheckIn)
            : null;
    final formattedCheckOut =
        rawCheckOut != null && rawCheckOut.isNotEmpty && rawCheckOut != '--'
            ? DateTimeManager.instance.formatToIstTime(rawCheckOut)
            : null;

    return DashboardModel(
      totalTasks: readInt('totalTasks', 'tasksCount'),
      overdueTasks: readInt('overdueTasks', 'overdueCount'),
      dueTodayTasks: readInt('dueTodayTasks', 'dueTodayCount'),
      incentiveAmount: readInt('incentiveAmount', 'todayIncentive'),
      notificationCount: json.integer('notificationCount'),
      checkInTime: formattedCheckIn,
      checkOutTime: formattedCheckOut,
      hoursWorked:
          json.stringOrNull('hoursWorked') ??
          attendance.stringOrNull('hoursWorked'),
      leaderboard: json.object('leaderboard') != null
          ? LeaderboardData.fromJson(json.object('leaderboard')!)
          : null,
      selfPosition: json.integer('selfPosition'),
    );
  }
}


