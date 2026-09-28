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

  DateTime _toKolkata(DateTime dateTime) {
    return tz.TZDateTime.from(dateTime.toUtc(), _indiaLocation);
  }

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

      final local = _toKolkata(parsed);

      return FormattedDateTime(
        date: DateFormat('d MMMM yyyy').format(local),
        time: DateFormat('hh:mm a').format(local),
        dateTime: DateFormat('dd MMM yyyy, hh:mm a').format(local),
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

    try {
      String normalized = _normalize(trimmed);

      if (!normalized.endsWith('Z') &&
          !normalized.contains('+') &&
          !RegExp(r'-\d\d:\d\d$').hasMatch(normalized) &&
          normalized.contains('T')) {
        normalized = '${normalized}Z';
      }

      final parsed = DateTime.tryParse(normalized);

      if (parsed != null) {
        return DateFormat('hh:mm a').format(_toKolkata(parsed));
      }
    } catch (_) {}

    final reg12 = RegExp(
      r'^(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?\s*([aApP][mM])$',
    );

    final match12 = reg12.firstMatch(trimmed);

    if (match12 != null) {
      int hour = int.parse(match12.group(1)!);
      final minute = int.parse(match12.group(2)!);
      final second = int.tryParse(match12.group(3) ?? '0') ?? 0;
      final period = match12.group(4)!.toUpperCase();

      if (hour < 1 || hour > 12 || minute > 59 || second > 59) {
        return trimmed;
      }

      if (period == 'PM' && hour < 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      final utc = DateTime.utc(
        1970,
        1,
        1,
        hour,
        minute,
        second,
      );

      return DateFormat('hh:mm a').format(_toKolkata(utc));
    }

    final reg24 = RegExp(
      r'^(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?$',
    );

    final match24 = reg24.firstMatch(trimmed);

    if (match24 != null) {
      final hour = int.parse(match24.group(1)!);
      final minute = int.parse(match24.group(2)!);
      final second = int.tryParse(match24.group(3) ?? '0') ?? 0;

      if (hour >= 0 &&
          hour < 24 &&
          minute >= 0 &&
          minute < 60 &&
          second >= 0 &&
          second < 60) {
        final utc = DateTime.utc(
          1970,
          1,
          1,
          hour,
          minute,
          second,
        );

        return DateFormat('hh:mm a').format(_toKolkata(utc));
      }
    }

    return trimmed;
  }

  String formatToIstDate(String? raw) {
    if (raw == null) return '-';

    final trimmed = raw.trim();

    if (trimmed.isEmpty || trimmed == '--' || trimmed == '-') {
      return '-';
    }

    try {
      String normalized = _normalize(trimmed);

      if (!normalized.endsWith('Z') &&
          !normalized.contains('+') &&
          !RegExp(r'-\d\d:\d\d$').hasMatch(normalized)) {
        normalized = '${normalized}Z';
      }

      final parsed = DateTime.tryParse(normalized);

      if (parsed != null) {
        return DateFormat('dd MMM yyyy').format(_toKolkata(parsed));
      }
    } catch (_) {}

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

  String _normalize(String value) {
    return value.replaceAll(' ', 'T').replaceAll('/', '-');
  }
}