import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('foreground dispatch is enabled only from onResume', () {
    final source = File(
      'android/app/src/main/kotlin/com/spirits/five/MainActivity.kt',
    ).readAsStringSync();
    final onNewIntent = RegExp(
      r'override fun onNewIntent\(intent: Intent\) \{([\s\S]*?)\n    \}',
    ).firstMatch(source);

    expect(onNewIntent, isNotNull);
    expect(
      onNewIntent!.group(1),
      isNot(contains('enableForegroundDispatch()')),
    );
    expect(
      source,
      contains(
        'override fun onResume() {\n        super.onResume()\n        enableForegroundDispatch()',
      ),
    );
  });

  test('NFC navigation schedules a frame before waiting for it', () {
    final source = File(
      'lib/features/nfc_inventory/services/nfc_auto_launcher.dart',
    ).readAsStringSync();
    final pushCaseDetails = RegExp(
      r'static void _pushCaseDetails\(NfcCaseRecord record\) \{([\s\S]*?)\n  \}',
    ).firstMatch(source);

    expect(pushCaseDetails, isNotNull);
    final body = pushCaseDetails!.group(1)!;
    expect(body.indexOf('scheduleFrame()'), greaterThanOrEqualTo(0));
    expect(
      body.indexOf('scheduleFrame()'),
      lessThan(body.indexOf('addPostFrameCallback')),
    );
  });
}
