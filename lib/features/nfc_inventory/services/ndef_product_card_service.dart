import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/ndef_record.dart';

import '../domain/product_card_codec.dart';

/// Raised for every tag-level problem, carrying a message fit to show the user.
class NfcTagFailure implements Exception {
  final String message;

  /// Whether retrying with the same tag is worth suggesting.
  final bool retryable;
  const NfcTagFailure(this.message, {this.retryable = false});

  @override
  String toString() => message;
}

/// What a discovered tag can actually do, as reported by the platform.
///
/// Capacity comes from the tag itself, never from what the packaging claims.
class NfcTagInfo {
  final String uid;
  final List<String> technologies;
  final String? ndefType;
  final bool supportsNdef;

  /// True for a blank tag that is NDEF-formattable but not yet formatted.
  final bool needsFormatting;

  /// Usable NDEF bytes reported by the tag, null until it is formatted.
  final int? capacityBytes;

  /// Bytes the current message occupies, 0 for an empty tag.
  final int usedBytes;
  final bool isWritable;
  final NfcProductCard? card;

  /// Why a non-empty tag could not be read as a case, if it could not.
  ///
  /// Lets the screen distinguish a blank sticker from a foreign or corrupt one
  /// instead of throwing either flavour at the user.
  final String? unreadableReason;

  const NfcTagInfo({
    required this.uid,
    required this.technologies,
    required this.supportsNdef,
    required this.needsFormatting,
    required this.capacityBytes,
    required this.usedBytes,
    required this.isWritable,
    this.ndefType,
    this.card,
    this.unreadableReason,
  });

  /// True until the tag holds a case: blank, empty or not ours.
  bool get isFree => card == null;

  /// Human readable summary of the silicon, e.g. `NTAG · ISO 14443-3A`.
  String get technologySummary {
    final parts = <String>[
      if (ndefType != null && ndefType!.isNotEmpty && ndefType! != 'Unknown')
        ndefType!,
      if (technologies.contains('android.nfc.tech.NfcA')) 'ISO 14443-3A',
      if (technologies.contains('android.nfc.tech.Ndef')) 'NDEF',
    ];
    return parts.isEmpty ? technologies.join(', ') : parts.join(' · ');
  }
}

/// Reads and writes Five Spirits inventory cases on NDEF Type 2 tags.
///
/// The stickers in use are NTAG-class tags (advertised as "144 bytes"): an
/// NDEF-record tag addressed through `android.nfc.tech.Ndef`. The previous
/// MIFARE Classic block-and-key driver cannot talk to them at all, so it was
/// removed rather than patched.
class NfcProductCardService {
  static const _sessionTimeout = Duration(seconds: 45);

  /// Scans a tag and reports its technology, real capacity and stored case.
  ///
  /// This is the single read path: it never throws for a blank or foreign tag,
  /// it describes them instead, so one scan answers "what is this sticker?".
  Future<NfcTagInfo> inspect() => _session((handle) async {
    final message = handle.ndef == null ? null : await handle.readMessage();
    return handle.describe(message);
  });

  /// Writes [card] to a tag and returns the tag as read back after writing.
  ///
  /// The tag's reported capacity and writability are checked before anything
  /// is sent, the message goes as one atomic NDEF write, and the result is
  /// re-read and compared so a half-finished write can never be reported as
  /// success.
  Future<NfcTagInfo> write(NfcProductCard card) async {
    final message = encodeMessage(card); // validates structure first
    final size = message.byteLength;

    var outcome = await _session((handle) async {
      final ndef = handle.ndef;
      if (ndef != null) {
        if (!ndef.isWritable) {
          throw const NfcTagFailure(
            'This tag is read-only or locked, so it cannot be written. '
            'Use a fresh sticker.',
          );
        }
        if (size > ndef.maxSize) {
          throw NfcTagFailure(
            'This case needs $size bytes but the tag only holds '
            '${ndef.maxSize} usable bytes. Shorten the IDs or remove '
            'products.',
          );
        }
        await handle.writeMessage(message);
        final back = await handle.readMessage();
        if (back == null) {
          throw const NfcTagFailure(
            'The tag could not be read back after writing. Hold it still '
            'and write again.',
            retryable: true,
          );
        }
        final stored = decodeMessage(back);
        if (!stored.sameContentAs(card)) {
          throw const NfcTagFailure(
            'Write verification failed: the tag holds different data than '
            'intended. Hold it still and write again.',
            retryable: true,
          );
        }
        return _WriteOutcome(
          uid: handle.uid,
          needsFormat: false,
          verified: true,
          info: handle.describe(back),
        );
      }
      final formatable = handle.formatable;
      if (formatable == null) {
        throw handle.unsupportedTagFailure();
      }
      await handle.format(message);
      return _WriteOutcome(
        uid: handle.uid,
        needsFormat: true,
        info: handle.describe(null),
      );
    });

    if (outcome.needsFormat) {
      // Formatting invalidates the tag handle, so confirm in a second scan.
      outcome = await _session((handle) async {
        final ndef = handle.ndef;
        if (ndef == null) {
          throw const NfcTagFailure(
            'The tag was formatted but could not be confirmed. Hold it '
            'still and read it again.',
            retryable: true,
          );
        }
        final readBack = await handle.readMessage();
        if (readBack == null || !looksLikeProductCard(readBack)) {
          throw const NfcTagFailure(
            'The tag was formatted but no case was found on it. Hold it '
            'still and write again.',
            retryable: true,
          );
        }
        final stored = decodeMessage(readBack);
        if (!stored.sameContentAs(card)) {
          throw const NfcTagFailure(
            'Write verification failed: the tag holds different data than '
            'intended. Hold it still and write again.',
            retryable: true,
          );
        }
        return _WriteOutcome(
          uid: handle.uid,
          needsFormat: false,
          verified: true,
          info: handle.describe(readBack),
        );
      });
    }

    if (!outcome.verified) {
      throw const NfcTagFailure(
        'The tag could not be confirmed after writing. Hold it still and '
        'scan it again to check what it holds.',
        retryable: true,
      );
    }

    return outcome.info;
  }

  /// Clears a tag so the sticker can be reused and returns it as now empty.
  ///
  /// Writes a minimal well-formed empty message rather than re-formatting or
  /// locking the tag, leaving it writable.
  Future<NfcTagInfo> erase() => _session((handle) async {
    final ndef = handle.ndef;
    if (ndef == null) {
      final formatable = handle.formatable;
      if (formatable == null) throw handle.unsupportedTagFailure();
      await handle.format(emptyMessage());
      return handle.describe(null);
    }
    if (!ndef.isWritable) {
      throw const NfcTagFailure(
        'This tag is read-only or locked, so it cannot be erased.',
      );
    }
    await handle.writeMessage(emptyMessage());
    final back = await handle.readMessage();
    if (back != null && !isEmptyMessage(back)) {
      throw const NfcTagFailure(
        'The tag did not confirm the erase. Hold it still and try again.',
        retryable: true,
      );
    }
    return handle.describe(back);
  });

  Future<T> _session<T>(Future<T> Function(_TagHandle handle) task) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      throw const NfcTagFailure(
        'NFC tags are read and written on the Android app only.',
      );
    }
    final availability = await NfcManager.instance.checkAvailability();
    if (availability != NfcAvailability.enabled) {
      throw NfcTagFailure(
        availability == NfcAvailability.disabled
            ? 'NFC is switched off. Enable it in Quick Settings and try again.'
            : 'This device has no NFC reader, so tags cannot be used.',
      );
    }

    final result = Completer<T>();
    var isProcessingDiscovery = false;
    await NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      noPlatformSoundsAndroid: false,
      onDiscovered: (tag) {
        // Reader mode rediscovers the same sticker while its handle is still
        // in use; process exactly one discovery per session.
        if (isProcessingDiscovery || result.isCompleted) return;
        isProcessingDiscovery = true;
        () async {
          try {
            final handle = await _TagHandle.discover(tag);
            final value = await task(handle);
            if (!result.isCompleted) result.complete(value);
          } catch (e, s) {
            if (!result.isCompleted) result.completeError(e, s);
          }
        }();
      },
    );

    try {
      return await result.future.timeout(
        _sessionTimeout,
        onTimeout: () => throw const NfcTagFailure(
          'No tag was found. Hold the sticker flat against the back of the '
          'phone, near the camera, and keep it still.',
          retryable: true,
        ),
      );
    } finally {
      await NfcManager.instance.stopSession();
    }
  }
}

/// Whether a message carries no application data (a freshly erased tag).
bool isEmptyMessage(NdefMessage message) =>
    message.records.isEmpty ||
    message.records.every((r) => r.typeNameFormat == TypeNameFormat.empty);

class _WriteOutcome {
  final String uid;
  final bool needsFormat;
  final bool verified;
  final NfcTagInfo info;

  const _WriteOutcome({
    required this.uid,
    required this.needsFormat,
    required this.info,
    this.verified = false,
  });
}

/// One discovered tag, bound to the session that found it.
class _TagHandle {
  final String uid;
  final List<String> technologies;
  final NdefAndroid? ndef;
  final NdefFormatableAndroid? formatable;
  final String? mifareSize;

  _TagHandle._({
    required this.uid,
    required this.technologies,
    required this.ndef,
    required this.formatable,
    this.mifareSize,
  });

  static Future<_TagHandle> discover(NfcTag tag) async {
    final androidTag = NfcTagAndroid.from(tag);
    if (androidTag == null) {
      throw const NfcTagFailure(
        'This tag cannot be read by this device. Try another sticker.',
      );
    }
    final classic = MifareClassicAndroid.from(tag);
    return _TagHandle._(
      uid: hex(androidTag.id),
      technologies: androidTag.techList,
      ndef: NdefAndroid.from(tag),
      formatable: NdefFormatableAndroid.from(tag),
      mifareSize: classic == null ? null : _describeClassic(classic),
    );
  }

  /// Explains why a tag is unusable, naming the silicon actually found.
  NfcTagFailure unsupportedTagFailure() {
    final classic = mifareSize;
    if (classic != null) {
      return NfcTagFailure(
        'This is a MIFARE Classic${classic.isEmpty ? '' : ' $classic'} card, '
        'which carries no NDEF data. Use the 144-byte NDEF stickers.',
      );
    }
    return NfcTagFailure(
      'This tag is not supported ($technologiesSummary). Use the '
      '144-byte NDEF stickers issued for inventory cases.',
    );
  }

  String get technologiesSummary => technologies
      .map((t) => t.split('.').last)
      .where((t) => t != 'NdefFormatable')
      .join(', ')
      .replaceAll('Nfc', 'NFC-');

  Future<NdefMessage?> readMessage() async {
    final ndef = this.ndef;
    if (ndef == null) {
      throw unsupportedTagFailure();
    }
    return _guard(() => ndef.getNdefMessage());
  }

  Future<void> writeMessage(NdefMessage message) =>
      _guard(() => ndef!.writeNdefMessage(message));

  Future<void> format(NdefMessage message) =>
      _guard(() => formatable!.format(message));

  /// Full report of this tag: silicon, capacity and whatever it holds.
  ///
  /// A tag holding another app's data or a corrupt case is described with the
  /// reason rather than thrown, so the screen can show a useful page.
  NfcTagInfo describe(NdefMessage? message) {
    NfcProductCard? card;
    String? reason;
    if (message != null && !isEmptyMessage(message)) {
      try {
        card = decodeMessage(message);
      } on ProductCardDecodingException catch (e) {
        reason = e.message;
      }
    }
    return NfcTagInfo(
      uid: uid,
      technologies: technologies,
      supportsNdef: ndef != null,
      needsFormatting: ndef == null && formatable != null,
      capacityBytes: ndef?.maxSize,
      usedBytes: message?.byteLength ?? 0,
      isWritable: ndef?.isWritable ?? false,
      ndefType: ndef?.type,
      card: card,
      unreadableReason: reason,
    );
  }

  static String _describeClassic(MifareClassicAndroid classic) =>
      switch (classic.size) {
        1024 => '1K',
        2048 => '2K',
        4096 => '4K',
        _ => '',
      };

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (e) {
      final detail = (e.message ?? e.code).toString();
      if (detail.contains('out of date') ||
          detail.contains('Tag lost') ||
          e.code == 'tag_not_found' ||
          detail.contains('lost')) {
        throw NfcTagFailure(
          'The tag moved during the operation. Hold it flat and still, '
          'then try again. Debug: $detail',
          retryable: true,
        );
      }
      if (e.code == 'not_supported') {
        throw NfcTagFailure('This device cannot use this tag. Debug: $detail');
      }
      throw NfcTagFailure('The tag operation failed: $detail', retryable: true);
    }
  }
}
