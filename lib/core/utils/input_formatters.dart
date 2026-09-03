import 'package:flutter/services.dart';

class InputFormatters {
  InputFormatters._();

  static final name = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))];
  static final email = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9@._+\-]'))];
  static final phone = [FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))];
  static final digits = [FilteringTextInputFormatter.digitsOnly];
  static final aadhar = [FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), LengthLimitingTextInputFormatter(12)];
  static final pincode = [FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), LengthLimitingTextInputFormatter(6)];
  static final address = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s,\-/.#]'))];
  static final alphanumeric = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]'))];
  static final amount = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))];
  static final percentage = [_PercentageInputFormatter()];
  static List<TextInputFormatter> marks(int maxValue) => [_MarksInputFormatter(maxValue: maxValue)];
  static List<TextInputFormatter> custom(String pattern) => [FilteringTextInputFormatter.allow(RegExp(pattern))];
  static final pin = [FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), LengthLimitingTextInputFormatter(4)];
  static final otp = [FilteringTextInputFormatter.allow(RegExp(r'[0-9]')), LengthLimitingTextInputFormatter(4)];
}

class _PercentageInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (text.startsWith('.')) return oldValue;
    if (text.length >= 2 && text[0] == '0' && text[1] != '.') return oldValue;
    if (!RegExp(r'^\d+\.?\d*$').hasMatch(text)) return oldValue;
    final parts = text.split('.');
    final intPart = int.tryParse(parts[0]);
    if (intPart != null && intPart > 100) return oldValue;
    if (parts.length == 2 && parts[1].length > 2) return oldValue;
    if (intPart == 100 && parts.length == 2 && parts[1].isNotEmpty) return oldValue;
    return newValue;
  }
}

class _MarksInputFormatter extends TextInputFormatter {
  final int maxValue;
  _MarksInputFormatter({required this.maxValue});
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (!RegExp(r'^\d+$').hasMatch(text)) return oldValue;
    if (text.length >= 2 && text.startsWith('0')) return oldValue;
    final val = int.tryParse(text);
    if (val != null && val > maxValue) return oldValue;
    return newValue;
  }
}
