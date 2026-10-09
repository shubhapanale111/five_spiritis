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

  static String? _parseHoursWorked(JsonSource json, JsonSource attendance) {
    const keys = [
      'hoursWorked',
      'hours_worked',
      'workHours',
      'work_hours',
      'totalHours',
      'total_hours',
      'hours',
      'workingHours',
      'working_hours',
      'totalHoursWorked',
      'total_hours_worked',
    ];

    dynamic rawVal;
    for (final k in keys) {
      if (json.map.containsKey(k) && json.map[k] != null) {
        rawVal = json.map[k];
        break;
      }
      if (attendance.map.containsKey(k) && attendance.map[k] != null) {
        rawVal = attendance.map[k];
        break;
      }
    }

    if (rawVal == null) return null;

    if (rawVal is num) {
      final double val = rawVal.toDouble();
      if (val <= 0) return '00h 00m';
      final int h = val.floor();
      final int m = ((val - h) * 60).round();
      return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m';
    }

    final str = rawVal.toString().trim();
    if (str.isEmpty || str == '--' || str == 'null' || str == '-') return null;

    // Handle "08:30" format -> "08h 30m"
    if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(str)) {
      final parts = str.split(':');
      final h = parts[0].padLeft(2, '0');
      final m = parts[1].padLeft(2, '0');
      return '${h}h ${m}m';
    }

    // Handle numeric string like "8.5" -> "08h 30m"
    final numVal = double.tryParse(str);
    if (numVal != null) {
      if (numVal <= 0) return '00h 00m';
      final int h = numVal.floor();
      final int m = ((numVal - h) * 60).round();
      return '${h.toString().padLeft(2, '0')}h ${m.toString().padLeft(2, '0')}m';
    }

    return str;
  }

  factory DashboardModel.fromJson(JsonSource json) {
    int readInt(String key, String alternate) =>
        json.integer(key, json.integer(alternate));
    // First-non-null integer across every accepted spelling, so an explicit
    // 0 from the API is preserved (JsonSource.integer would otherwise let a
    // top-level default shadow a legitimate zero).
    int pick(List<int?> candidates) {
      for (final v in candidates) {
        if (v != null) return v;
      }
      return 0;
    }

    // The dashboard API now nests task counters under `data.taskSummary`
    // with keys total / overdue / dueToday. Prefer those, then fall back to
    // the legacy flat top-level spellings so older payloads still parse.
    final taskSummary = json.objectOrEmpty('taskSummary');

    final attendance = json.object('attendance') ?? const JsonSource({});
    final rawCheckIn =
        json.stringOrNull('checkInTime') ??
        attendance.stringOrNull('checkInTime') ??
        json.stringOrNull('checkIn') ??
        attendance.stringOrNull('checkIn') ??
        json.stringOrNull('check_in') ??
        attendance.stringOrNull('check_in');
    final rawCheckOut =
        json.stringOrNull('checkOutTime') ??
        attendance.stringOrNull('checkOutTime') ??
        json.stringOrNull('checkOut') ??
        attendance.stringOrNull('checkOut') ??
        json.stringOrNull('check_out') ??
        attendance.stringOrNull('check_out');

    final formattedCheckIn =
        rawCheckIn != null && rawCheckIn.isNotEmpty && rawCheckIn != '--'
        ? DateTimeManager.instance.formatToIstTime(rawCheckIn)
        : null;
    final formattedCheckOut =
        rawCheckOut != null && rawCheckOut.isNotEmpty && rawCheckOut != '--'
        ? DateTimeManager.instance.formatToIstTime(rawCheckOut)
        : null;

    return DashboardModel(
      totalTasks: pick([
        taskSummary.integerOrNull('total'),
        json.integerOrNull('totalTasks'),
        json.integerOrNull('tasksCount'),
      ]),
      overdueTasks: pick([
        taskSummary.integerOrNull('overdue'),
        json.integerOrNull('overdueTasks'),
        json.integerOrNull('overdueCount'),
      ]),
      dueTodayTasks: pick([
        taskSummary.integerOrNull('dueToday'),
        json.integerOrNull('dueTodayTasks'),
        json.integerOrNull('dueTodayCount'),
      ]),
      incentiveAmount: readInt('incentiveAmount', 'todayIncentive'),
      notificationCount: json.integer('notificationCount'),
      checkInTime: formattedCheckIn,
      checkOutTime: formattedCheckOut,
      hoursWorked: _parseHoursWorked(json, attendance),
      leaderboard: json.objectOf('leaderboard', LeaderboardData.fromJson),
      selfPosition: json.integer('selfPosition'),
    );
  }
}
