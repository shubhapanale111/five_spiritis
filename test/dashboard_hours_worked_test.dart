import 'package:flutter_test/flutter_test.dart';
import 'package:five_spirits/core/base/json_source.dart';
import 'package:five_spirits/data/models/dashboard_model.dart';

void main() {
  group('DashboardModel hoursWorked parsing tests', () {
    test('parses hoursWorked from root JSON string', () {
      final json = JsonSource({
        'hoursWorked': '04h 15m',
      });
      final model = DashboardModel.fromJson(json);
      expect(model.hoursWorked, equals('04h 15m'));
    });

    test('parses hoursWorked from attendance object string', () {
      final json = JsonSource({
        'attendance': {
          'hoursWorked': '05h 30m',
        },
      });
      final model = DashboardModel.fromJson(json);
      expect(model.hoursWorked, equals('05h 30m'));
    });

    test('parses hours_worked (snake_case) from attendance object', () {
      final json = JsonSource({
        'attendance': {
          'hours_worked': '06h 45m',
        },
      });
      final model = DashboardModel.fromJson(json);
      expect(model.hoursWorked, equals('06h 45m'));
    });

    test('parses numeric hoursWorked (double or int) from API', () {
      final json1 = JsonSource({
        'attendance': {
          'hoursWorked': 4.5,
        },
      });
      final model1 = DashboardModel.fromJson(json1);
      expect(model1.hoursWorked, equals('04h 30m'));

      final json2 = JsonSource({
        'attendance': {
          'hoursWorked': 8,
        },
      });
      final model2 = DashboardModel.fromJson(json2);
      expect(model2.hoursWorked, equals('08h 00m'));
    });

    test('parses time format "08:30" to "08h 30m"', () {
      final json = JsonSource({
        'attendance': {
          'hoursWorked': '08:30',
        },
      });
      final model = DashboardModel.fromJson(json);
      expect(model.hoursWorked, equals('08h 30m'));
    });

    test('returns null when hoursWorked is absent or empty or invalid', () {
      final json = JsonSource({
        'attendance': {
          'hoursWorked': '--',
        },
      });
      final model = DashboardModel.fromJson(json);
      expect(model.hoursWorked, isNull);
    });
  });
}
