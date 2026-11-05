import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app.dart';
import '../../../../data/repositories/product_repository.dart';
import '../domain/nfc_case_record.dart';
import '../domain/product_card_codec.dart';
import '../presentation/nfc_case_details_screen.dart';

/// Manages NFC auto-open on cold launch and foreground tag dispatch via
/// a MethodChannel bridged from [MainActivity].
///
/// The stream [onTagScanned] is kept intentionally separate from
/// [_navigateToCaseDetails] so screens that handle navigation themselves
/// (e.g. NfcReadScreen) can opt-in to the stream and skip the global nav.
class NfcAutoLauncher {
  static const _channel = MethodChannel('com.spirits.five/nfc');

  // Broadcast stream that UI screens listen to if they want tag events.
  static final _scannedController = StreamController<NfcCaseRecord>.broadcast();
  static Stream<NfcCaseRecord> get onTagScanned => _scannedController.stream;

  // Set to true while a navigation push is already scheduled so we don't
  // stack duplicate routes when the same tag re-fires.
  static bool _navigationPending = false;

  /// When a screen (e.g. [NfcReadScreen]) handles its own NFC navigation via
  /// [onTagScanned], it sets this to [true] in [initState] and [false] in
  /// [dispose]. This prevents [_pushCaseDetails] from firing a redundant push.
  static bool suppressGlobalNavigation = false;

  static NfcCaseRecord? _initialRecord;
  static bool _initialized = false;

  /// Whether a tag was scanned when the app was cold-started.
  static bool get hasInitialTag => _initialRecord != null;

  /// Consume and return the cold-launch record (clears it after one use).
  static NfcCaseRecord? consumeInitialRecord() {
    final record = _initialRecord;
    _initialRecord = null;
    return record;
  }

  /// Call once in [main] before [runApp].
  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler(_handleNativeCall);

    try {
      // Ask native if the app was cold-launched by an NFC tap.
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getInitialNfcTag',
      );
      if (raw != null) {
        final record = await _parseTagData(Map<String, dynamic>.from(raw));
        if (record != null) {
          _initialRecord = record;
          await NfcCaseStorage.save(record);
          // SplashScreen will read _initialRecord via consumeInitialRecord().
        }
      }
      await _channel.invokeMethod('setFlutterReady');
    } catch (e) {
      debugPrint('[NfcAutoLauncher] init error: $e');
    }
  }

  // ── native → dart callback ──────────────────────────────────────────────

  static Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method != 'onNfcScanned') return;
    try {
      final raw = Map<String, dynamic>.from(call.arguments as Map);
      final record = await _parseTagData(raw);
      if (record == null) return;

      await NfcCaseStorage.save(record);

      // Notify any listening UI (NfcReadScreen uses this to handle the event
      // itself without triggering the global push below).
      _scannedController.add(record);

      // Only fire the global push when no active screen has opted in to handle
      // navigation itself (suppressGlobalNavigation == false).
      if (!suppressGlobalNavigation) {
        _pushCaseDetails(record);
      }
    } catch (e) {
      debugPrint('[NfcAutoLauncher] onNfcScanned error: $e');
    }
  }

  // ── global navigation ───────────────────────────────────────────────────

  /// Push NfcCaseDetailsScreen on top of whatever is currently visible.
  static void _pushCaseDetails(NfcCaseRecord record) {
    if (_navigationPending) return;
    _navigationPending = true;

    // A platform-channel callback can arrive while Flutter is idle. Request a
    // frame so this callback is not delayed until the user's next interaction.
    WidgetsBinding.instance.scheduleFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = FiveSpiritsApp.navigatorKey.currentState;
      if (nav != null) {
        nav
            .push(
              MaterialPageRoute(
                builder: (_) => NfcCaseDetailsScreen(
                  caseRecord: record,
                  isRecentlyScanned: true,
                ),
              ),
            )
            .whenComplete(() => _navigationPending = false);
      } else {
        _navigationPending = false;
      }
    });
  }

  // ── payload parsing ─────────────────────────────────────────────────────

  static Future<NfcCaseRecord?> _parseTagData(Map<String, dynamic> data) async {
    final payloadRaw = data['payload'];
    if (payloadRaw == null) return null;

    final Uint8List bytes;
    if (payloadRaw is Uint8List) {
      bytes = payloadRaw;
    } else if (payloadRaw is List) {
      bytes = Uint8List.fromList(payloadRaw.cast<int>());
    } else {
      return null;
    }

    try {
      final card = decodePayload(bytes);
      final productId = card.items.isNotEmpty ? card.items.first.productId : '';
      final quantity = card.items.isNotEmpty ? card.items.first.quantity : 1;

      String productName = productId;
      String? productSize;
      String? imageUrl;

      if (productId.isNotEmpty) {
        try {
          final p = await resolveProductRepository().getProductById(productId);
          if (p != null) {
            productName = p.name;
            productSize = p.size;
            imageUrl = p.imageUrl;
          }
        } catch (_) {}
      }

      return NfcCaseRecord(
        caseId: card.caseId,
        productId: productId,
        productName: productName,
        productSize: productSize,
        productCode: productId,
        imageUrl: imageUrl,
        quantity: quantity,
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('[NfcAutoLauncher] decode failed: $e');
      return null;
    }
  }
}
