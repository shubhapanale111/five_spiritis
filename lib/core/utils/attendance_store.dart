class AttendanceStore {
  static String? checkInTime; // e.g. 08:45 AM
  static String? checkOutTime; // e.g. 06:30 PM
  static double? latitude;
  static double? longitude;

  static bool get isCheckedIn =>
      checkInTime != null &&
      checkInTime!.isNotEmpty &&
      checkInTime != '--' &&
      (checkOutTime == null || checkOutTime!.isEmpty || checkOutTime == '--');

  static bool get isCheckedOut =>
      checkOutTime != null && checkOutTime!.isNotEmpty && checkOutTime != '--';

  static set isCheckedIn(bool value) {
    if (!value) {
      checkInTime = null;
    }
  }

  static void setCheckedIn(String time) {
    checkInTime = time;
    checkOutTime = null;
  }

  static void setCheckedOut(String time) {
    checkOutTime = time;
  }

  static void setCoordinates(double lat, double lng) {
    latitude = lat;
    longitude = lng;
  }

  static void clear() {
    checkInTime = null;
    checkOutTime = null;
    latitude = null;
    longitude = null;
  }
}
