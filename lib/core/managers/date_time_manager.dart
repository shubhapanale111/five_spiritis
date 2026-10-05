import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class FormattedDateTime {
  final String date;
  final String time;
  final String dateTime;

  FormattedDateTime({
    required this.date,
    required this.time,
    required this.dateTime,
  });
}

class DateTimeManager {
  DateTimeManager._();

  static final DateTimeManager instance = DateTimeManager._();

  static const String _indiaTimezone = 'Asia/Kolkata';

  tz.Location get _indiaLocation => tz.getLocation(_indiaTimezone);

  void initialize() {
    tz.initializeTimeZones();
  }

  DateTime get nowIst => tz.TZDateTime.now(_indiaLocation);

  DateTime get nowKolkata => nowIst;

  String get currentIstTimeString {
    return DateFormat('hh:mm a').format(nowIst);
  }

  String get currentIstDateString {
    return DateFormat('dd MMM yyyy').format(nowIst);
  }

  String toServerFormat(String inputDate) {
    try {
      final inputFormat = DateFormat('yyyy-MM-dd hh:mm a');
      final parsed = inputFormat.parseStrict(inputDate);

      final indiaDateTime = tz.TZDateTime(
        _indiaLocation,
        parsed.year,
        parsed.month,
        parsed.day,
        parsed.hour,
        parsed.minute,
        parsed.second,
        parsed.millisecond,
        parsed.microsecond,
      );

      return DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'")
          .format(indiaDateTime.toUtc());
    } catch (_) {
      return inputDate;
    }
  }

  FormattedDateTime fromServerFormat(String dateString) {
    try {
      String normalized = _normalize(dateString);

      if (!normalized.endsWith('Z') &&
          !normalized.contains('+') &&
          !RegExp(r'-\d\d:\d\d$').hasMatch(normalized)) {
        normalized = '${normalized}Z';
      }

      final parsed = DateTime.tryParse(normalized);

      if (parsed == null) {
        return FormattedDateTime(
          date: '-',
          time: '-',
          dateTime: '-',
        );
      }

      // Return raw date/time as-is from backend (already in IST)
      return FormattedDateTime(
        date: DateFormat('d MMMM yyyy').format(parsed),
        time: DateFormat('hh:mm a').format(parsed),
        dateTime: DateFormat('dd MMM yyyy, hh:mm a').format(parsed),
      );
    } catch (_) {
      return FormattedDateTime(
        date: '-',
        time: '-',
        dateTime: '-',
      );
    }
  }

  String formatToIstTime(String? raw) {
    if (raw == null) return '--';

    final trimmed = raw.trim();

    if (trimmed.isEmpty || trimmed == '--' || trimmed == '-') {
      return '--';
    }

    // Return raw time as-is (already in IST from backend)
    // No timezone conversion needed
    return trimmed;
  }

  String formatToIstDate(String? raw) {
    if (raw == null) return '-';

    final trimmed = raw.trim();

    if (trimmed.isEmpty || trimmed == '--' || trimmed == '-') {
      return '-';
    }

    // Return raw date as-is (already in IST from backend)
    // No timezone conversion needed
    return trimmed;
  }

  String toIso(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String toDisplay(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  String toTimeDisplay(DateTime date) {
    return DateFormat('hh:mm a').format(date);
  }

  String toDateTimeDisplay(DateTime date) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  DateTime? parseIso(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    return DateTime.tryParse(_normalize(raw.trim()));
  }

  String formatForDisplay(String? iso) {
    final dt = parseIso(iso);

    if (dt == null) {
      return '-';
    }

    return toDisplay(dt);
  }

  String formatToIstDateFromDateTime(DateTime dt) {
    // Assume DateTime is in UTC or local time, convert to IST
    tz.TZDateTime tzDt = tz.TZDateTime.from(dt, _indiaLocation);
    return DateFormat('d MMM yyyy').format(tzDt);
  }

  String formatToIstTimeFromDateTime(DateTime dt) {
    // Assume DateTime is in UTC or local time, convert to IST
    tz.TZDateTime tzDt = tz.TZDateTime.from(dt, _indiaLocation);
    return DateFormat('hh:mm a').format(tzDt);
  }

  String _normalize(String value) {
    return value.replaceAll(' ', 'T').replaceAll('/', '-');
  }
}