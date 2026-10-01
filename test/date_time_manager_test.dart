import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/base/json_source.dart';
import 'package:five_spirits/core/managers/date_time_manager.dart';
import 'package:five_spirits/data/models/dashboard_model.dart';

void main() {
  group('DateTimeManager IST conversion tests', () {
    final dtm = DateTimeManager.instance;

    test('formatToIstTime converts UTC 12-hour strings to IST', () {
      // 06:19 AM UTC + 5:30 -> 11:49 AM IST
      expect(dtm.formatToIstTime('06:19 AM'), '11:49 AM');
      expect(dtm.formatToIstTime('6:19 AM'), '11:49 AM');
      expect(dtm.formatToIstTime('06:19:00 AM'), '11:49 AM');

      // 06:19 PM UTC + 5:30 -> 11:49 PM IST
      expect(dtm.formatToIstTime('06:19 PM'), '11:49 PM');
      expect(dtm.formatToIstTime('6:19 PM'), '11:49 PM');

      // 12:00 AM UTC + 5:30 -> 05:30 AM IST
      expect(dtm.formatToIstTime('12:00 AM'), '05:30 AM');

      // 12:00 PM UTC + 5:30 -> 05:30 PM IST
      expect(dtm.formatToIstTime('12:00 PM'), '05:30 PM');
    });

    test('formatToIstTime converts UTC 24-hour strings to IST', () {
      expect(dtm.formatToIstTime('06:19:00'), '11:49 AM');
      expect(dtm.formatToIstTime('06:19'), '11:49 AM');
      expect(dtm.formatToIstTime('18:19:00'), '11:49 PM');
      expect(dtm.formatToIstTime('00:00:00'), '05:30 AM');
    });

    test('formatToIstTime converts ISO strings to IST', () {
      expect(dtm.formatToIstTime('2026-03-28T06:19:00.000Z'), '11:49 AM');
      expect(dtm.formatToIstTime('2026-03-28T06:19:00Z'), '11:49 AM');
      expect(dtm.formatToIstTime('2026-03-28 06:19:00'), '11:49 AM');
    });

    test(
      'formatToIstTime handles null, empty, and placeholders gracefully',
      () {
        expect(dtm.formatToIstTime(null), '--');
        expect(dtm.formatToIstTime(''), '--');
        expect(dtm.formatToIstTime('  '), '--');
        expect(dtm.formatToIstTime('--'), '--');
        expect(dtm.formatToIstTime('-'), '--');
      },
    );

    test('formatToIstDate converts UTC ISO dates to IST format', () {
      expect(dtm.formatToIstDate('2026-03-28T06:19:00.000Z'), '28 Mar 2026');
      expect(dtm.formatToIstDate(null), '-');
      expect(dtm.formatToIstDate(''), '-');
    });

    test('fromServerFormat correctly populates FormattedDateTime in IST', () {
      final formatted = dtm.fromServerFormat('2026-03-28T06:19:00.000Z');
      expect(formatted.time, '11:49 AM');
      expect(formatted.date, '28 March 2026');
      expect(formatted.dateTime, '28 Mar 2026, 11:49 AM');
    });

    test('currentIstTimeString returns valid hh:mm a string', () {
      final time = dtm.currentIstTimeString;
      expect(RegExp(r'^\d{2}:\d{2}\s+(AM|PM)$').hasMatch(time), isTrue);
    });
  });

  group('DashboardModel IST conversion tests', () {
    test('DashboardModel converts checkInTime and checkOutTime to IST', () {
      final json = JsonSource({
        'attendance': {
          'checkInTime': '06:19 AM',
          'checkOutTime': '06:19 PM',
          'hoursWorked': '12h 00m',
        },
      });

      final model = DashboardModel.fromJson(json);
      expect(model.checkInTime, '11:49 AM');
      expect(model.checkOutTime, '11:49 PM');
      expect(model.hoursWorked, '12h 00m');
    });

    test('DashboardModel handles ISO checkInTime and checkOutTime', () {
      final json = JsonSource({
        'checkInTime': '2026-03-28T06:19:00.000Z',
        'checkOutTime': '2026-03-28T15:30:00.000Z',
      });

      final model = DashboardModel.fromJson(json);
      expect(model.checkInTime, '11:49 AM');
      expect(model.checkOutTime, '09:00 PM');
    });

    test('DashboardModel reads own leaderboard entry position', () {
      final json = JsonSource({
        'leaderboard': {
          '_id': 'employee-1',
          'employeeName': 'Nidhi agrawal',
          'totalUnitsSold': 48,
          'totalAmount': 176362,
          'saleCount': 23,
          'position': 1,
        },
        'selfPosition': 0,
      });

      final model = DashboardModel.fromJson(json);

      expect(model.leaderboard?.employeeName, 'Nidhi agrawal');
      expect(model.leaderboard?.totalUnitsSold, 48);
      expect(model.leaderboard?.position, 1);
      expect(model.selfPosition, 0);
    });
  });
}
