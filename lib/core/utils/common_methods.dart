import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'toast_helper.dart';

class CommonMethods {
  CommonMethods._();

  /// Indian digit grouping: thousands, then lakhs/crores (primary 3, secondary 2).
  static final NumberFormat _indianAmountFormat = NumberFormat('#,##,##0');

  static bool isValidEmail(String email) {
    return RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$")
        .hasMatch(email);
  }

  static String getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      final w = parts.first;
      return w.length >= 2 ? '${w[0]}${w[1]}'.toUpperCase() : w[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    final i = (math.log(bytes) / math.log(1024)).floor();
    final size = bytes / (1 << (10 * i));
    return '${size.toStringAsFixed(i == 0 ? 0 : 1)} ${suffixes[i]}';
  }

  static String toTitleCase(String input) {
    return input.split(RegExp(r'\s+')).map((w) {
      if (w.isEmpty) return w;
      return '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}';
    }).join(' ');
  }

  static String getSnackCase(String? title) {
    return (title ?? '').toLowerCase().replaceAll(' ', '_');
  }

  static double? toDouble(dynamic value) {
    if (value is int) return value * 1.0;
    if (value is double) return value;
    return double.tryParse(value.toString());
  }

  static String getCurrentAcademicYear() {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month;
    return month >= 7 ? '$year-${year + 1}' : '${year - 1}-$year';
  }

  static void showSnack(BuildContext context, String message, {bool isError = false}) {
    ToastHelper.show(context, message, isError: isError);
  }

  static String formatDateForDisplay(DateTime date) => DateFormat('dd MMM yyyy').format(date);
  static String formatDateToIso(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
  static String formatTimeForDisplay(DateTime date) => DateFormat('hh:mm a').format(date);

  /// Formats [amount] in Indian digit grouping (e.g. 123456 -> 1,23,456).
  static String formatIndianAmount(int amount) =>
      _indianAmountFormat.format(amount);
}
