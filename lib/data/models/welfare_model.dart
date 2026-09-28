import '../../core/base/json_source.dart';

class WelfareModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final int annualFareAmount;
  final String startDate;
  final String description;
  final bool active;
  final List<String> employeeIds;
  final List<String> employeeNames;
  final String? createdAt;
  final String? updatedAt;

  const WelfareModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.annualFareAmount,
    required this.startDate,
    required this.description,
    this.active = true,
    this.employeeIds = const [],
    this.employeeNames = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory WelfareModel.fromJson(JsonSource json) => WelfareModel(
        id: json.string('_id', json.string('id')),
        employeeId: json.string('employeeId'),
        employeeName: json.string('employeeName'),
        annualFareAmount: json.integer('annualFareAmount'),
        startDate: json.string('startDate'),
        description: json.string('description'),
        active: json.boolean('active', true),
        employeeIds: json.stringList('employeeIds'),
        employeeNames: json.stringList('employeeNames'),
        createdAt: json.stringOrNull('createdAt'),
        updatedAt: json.stringOrNull('updatedAt'),
      );

  String get formattedAmount {
    final digits = annualFareAmount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    final sign = annualFareAmount < 0 ? '-' : '';
    return '$sign₹$buffer';
  }
}
