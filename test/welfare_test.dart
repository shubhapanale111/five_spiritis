import 'package:five_spirits/core/base/json_source.dart';
import 'package:five_spirits/data/models/welfare_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WelfareModel parses the welfares list item', () {
    final item = WelfareModel.fromJson(JsonSource({
      '_id': '6aba008d3d28391ae8e8b693',
      'employeeId': '6aaa6f7826b168cf083b0a68',
      'employeeName': 'Nidhi agrawal',
      'annualFareAmount': 50000,
      'startDate': '2026-10-01',
      'description': 'Employee Wellness Program',
      'active': true,
      'employeeIds': ['6ab4d74d2c812dfdb022b206', '6aaa6fb326b168cf083b0a83'],
      'employeeNames': ['Tushar Girish Sonsare', 'Shankar Swami'],
    }));

    expect(item.id, '6aba008d3d28391ae8e8b693');
    expect(item.employeeName, 'Nidhi agrawal');
    expect(item.annualFareAmount, 50000);
    expect(item.formattedAmount, '₹50,000');
    expect(item.startDate, '2026-10-01');
    expect(item.description, 'Employee Wellness Program');
    expect(item.active, true);
    expect(item.employeeNames, ['Tushar Girish Sonsare', 'Shankar Swami']);
  });

  test('JsonSource.stringList ignores non-lists and blank values', () {
    final json = JsonSource({
      'names': ['A', '', null, 'B'],
      'missing': 'not-a-list',
    });
    expect(json.stringList('names'), ['A', 'B']);
    expect(json.stringList('missing'), isEmpty);
  });
}
