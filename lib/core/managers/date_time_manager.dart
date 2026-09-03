import 'package:intl/intl.dart';

class FormattedDateTime {
  final String date;
  final String time;
  final String dateTime;
  FormattedDateTime({required this.date, required this.time, required this.dateTime});
}

class DateTimeManager {
  DateTimeManager._();
  static final DateTimeManager instance = DateTimeManager._();

  // Server: UTC ISO "2025-09-02T10:00:00.000Z" <-> IST display
  String toServerFormat(String inputDate) {
    try {
      final inputFormat = DateFormat('yyyy-MM-dd hh:mm a');
      final parsed = inputFormat.parseStrict(inputDate);
      final utc = parsed.toUtc().add(const Duration(hours: -5, minutes: -30));
      return DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").format(utc);
    } catch (_) {
      return inputDate;
    }
  }

  FormattedDateTime fromServerFormat(String dateString) {
    try {
      DateTime? parsed = DateTime.tryParse(_normalize(dateString));
      if (parsed == null) return FormattedDateTime(date: '-', time: '-', dateTime: '-');
      final local = parsed.toUtc().add(const Duration(hours: 5, minutes: 30));
      return FormattedDateTime(
        date: DateFormat('d MMMM yyyy').format(local),
        time: DateFormat('hh:mm a').format(local),
        dateTime: DateFormat('dd MMM yyyy, hh:mm a').format(local),
      );
    } catch (_) {
      return FormattedDateTime(date: '-', time: '-', dateTime: '-');
    }
  }

  String toIso(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
  String toDisplay(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  String toTimeDisplay(DateTime date) => DateFormat('hh:mm a').format(date);
  String toDateTimeDisplay(DateTime date) => DateFormat('dd MMM yyyy, hh:mm a').format(date);

  DateTime? parseIso(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(_normalize(raw));
  }

  String formatForDisplay(String? iso) {
    final dt = parseIso(iso);
    if (dt == null) return '-';
    return toDisplay(dt);
  }

  String _normalize(String s) => s.replaceAll(' ', 'T').replaceAll('/', '-');
}
