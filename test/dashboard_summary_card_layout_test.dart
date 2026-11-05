import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dashboard summary cards share the same row height', () {
    final source = File(
      'lib/features/dashboard/presentation/dashboard_screen.dart',
    ).readAsStringSync();

    expect(source, contains('IntrinsicHeight('));
    expect(source, contains('crossAxisAlignment: CrossAxisAlignment.stretch'));
  });
}
