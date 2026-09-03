class AttendanceStore {
  static String? checkInTime; // e.g. 08:45 AM
  static bool get isCheckedIn => checkInTime != null;
  static void setCheckedIn(String time) => checkInTime = time;
  static void clear() => checkInTime = null;
}
