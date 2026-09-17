class AttendanceStore {
  static String? checkInTime; // e.g. 08:45 AM
  static double? latitude;
  static double? longitude;
  static bool get isCheckedIn => checkInTime != null;
  static set isCheckedIn(bool value) {
    if (!value) {
      checkInTime = null;
    }
  }
  static void setCheckedIn(String time) => checkInTime = time;
  static void setCoordinates(double lat, double lng) {
    latitude = lat;
    longitude = lng;
  }

  static void clear() {
    checkInTime = null;
    latitude = null;
    longitude = null;
  }
}
