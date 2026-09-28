import '../../core/base/json_source.dart';

class DashboardModel {
  final int totalTasks;
  final int overdueTasks;
  final int dueTodayTasks;
  final int incentiveAmount;
  final int notificationCount;
  final String? checkInTime;
  final String? checkOutTime;
  final String? hoursWorked;

  const DashboardModel({
    this.totalTasks = 0,
    this.overdueTasks = 0,
    this.dueTodayTasks = 0,
    this.incentiveAmount = 0,
    this.notificationCount = 0,
    this.checkInTime,
    this.checkOutTime,
    this.hoursWorked,
  });

  factory DashboardModel.fromJson(JsonSource json) {
    int readInt(String key, String alternate) =>
        json.integer(key, json.integer(alternate));

    final attendance = json.object('attendance') ?? const JsonSource({});
    return DashboardModel(
      totalTasks: readInt('totalTasks', 'tasksCount'),
      overdueTasks: readInt('overdueTasks', 'overdueCount'),
      dueTodayTasks: readInt('dueTodayTasks', 'dueTodayCount'),
      incentiveAmount: readInt('incentiveAmount', 'todayIncentive'),
      notificationCount: json.integer('notificationCount'),
      checkInTime:
          json.stringOrNull('checkInTime') ??
          attendance.stringOrNull('checkInTime'),
      checkOutTime:
          json.stringOrNull('checkOutTime') ??
          attendance.stringOrNull('checkOutTime'),
      hoursWorked:
          json.stringOrNull('hoursWorked') ??
          attendance.stringOrNull('hoursWorked'),
    );
  }
}

