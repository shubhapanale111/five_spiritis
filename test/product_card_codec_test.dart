import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:five_spirits/features/nfc_inventory/domain/product_card_codec.dart';

/// The usable NDEF memory an NTAG213 sticker reports on Android.
///
/// Tests assert against this figure rather than the "144 bytes" on the packet,
/// because the platform value is what the app compares writes against.
const ntag213Capacity = 144;

NfcProductCard card({
  String caseId = 'CASE-2024-018',
  List<ProductCardItem> items = const [
    ProductCardItem(productId: 'P1001', quantity: 25),
  ],
}) => NfcProductCard(caseId: caseId, items: items);

Uint8List tamper(Uint8List payload) {
  final copy = Uint8List.fromList(payload);
  copy[copy.length - 6] ^= 0xff; // a quantity byte, inside the checksum
  return copy;
}

void main() {
  group('encode / decode round trip', () {
    test('preserves case ID, product ID and quantity', () {
      final decoded = decodePayload(encodePayload(card()));
      expect(decoded.caseId, 'CASE-2024-018');
      expect(decoded.items, const [
        ProductCardItem(productId: 'P1001', quantity: 25),
      ]);
      expect(decoded.sameContentAs(card()), isTrue);
    });

    test('preserves several products in order', () {
      final source = card(
        items: const [
          ProductCardItem(productId: 'P1001', quantity: 25),
          ProductCardItem(productId: 'ABC', quantity: 0),
          ProductCardItem(productId: '604f9c1e2a', quantity: 65535),
        ],
      );
      expect(
        decodePayload(encodePayload(source)).sameContentAs(source),
        isTrue,
      );
    });

    test('trims surrounding whitespace from identifiers', () {
      final decoded = decodePayload(
        encodePayload(
          card(
            caseId: '  CASE-1  ',
            items: const [ProductCardItem(productId: ' P9 ', quantity: 3)],
          ),
        ),
      );
      expect(decoded.caseId, 'CASE-1');
      expect(decoded.items.single.productId, 'P9');
    });

    test('starts with the FSIN magic and the format version', () {
      final payload = encodePayload(card());
      expect(String.fromCharCodes(payload.take(4)), 'FSIN');
      expect(payload[4], 2);
    });

    test('survives the full message round trip', () {
      final decoded = decodeMessage(encodeMessage(card()));
      expect(decoded.sameContentAs(card()), isTrue);
    });

    test('uses the Five Spirits MIME type for Android NFC dispatch', () {
      final record = encodeMessage(card()).records.single;

      expect(record.typeNameFormat, TypeNameFormat.media);
      expect(String.fromCharCodes(record.type), 'application/x-fsin');
    });
  });

  group('memory budget', () {
    test('a typical single-product case fits a 144-byte tag', () {
      expect(encodedSize(card()), lessThanOrEqualTo(ntag213Capacity));
    });

    test('a Mongo-style ObjectId and UUID-length case ID still fits', () {
      final source = card(
        caseId: '64a1f2c3d4e5f60718293a4b',
        items: const [
          ProductCardItem(
            productId: '019cf7d2-6b3e-7a1c-9f21-44bd0ca8e5f1',
            quantity: 120,
          ),
        ],
      );
      expect(encodedSize(source), lessThanOrEqualTo(ntag213Capacity));
    });

    test('grows monotonically with every product added', () {
      final items = [
        for (var i = 0; i < maxItems; i++)
          ProductCardItem(
            productId: 'P${i.toString().padLeft(4, '0')}',
            quantity: i,
          ),
      ];
      final sizes = [
        for (var count = 1; count <= maxItems; count++)
          encodedSize(card(items: items.sublist(0, count))),
      ];
      expect(sizes, hasLength(maxItems));
      for (var i = 1; i < sizes.length; i++) {
        expect(sizes[i], greaterThan(sizes[i - 1]));
      }
      expect(sizes.last, lessThanOrEqualTo(ntag213Capacity));
    });

    test(
      'a maximum-length card overflows the sticker and must be rejected',
      () {
        final oversized = card(
          caseId: 'C' * maxCaseIdLength,
          items: [
            for (var i = 0; i < maxItems; i++)
              ProductCardItem(productId: 'P' * maxProductIdLength, quantity: i),
          ],
        );
        expect(encodedSize(oversized), greaterThan(ntag213Capacity));
      },
    );

    test('record headers are counted, not just the payload', () {
      final payload = encodePayload(card());
      expect(encodedSize(card()), greaterThan(payload.length));
      expect(encodedSize(card()), payload.length + nfcMimeType.length + 3);
    });
  });

  group('write validation', () {
    test('rejects an empty case ID', () {
      expect(
        () => encodePayload(card(caseId: '   ')),
        throwsA(
          isA<ProductCardValidationException>().having(
            (e) => e.message,
            'message',
            contains('Case ID is required'),
          ),
        ),
      );
    });

    test('rejects a case ID longer than the format allows', () {
      expect(
        () => encodePayload(card(caseId: 'C' * (maxCaseIdLength + 1))),
        throwsA(isA<ProductCardValidationException>()),
      );
    });

    test('rejects non-ASCII identifiers, which have no fixed width', () {
      expect(
        () => encodePayload(card(caseId: 'CASE-É-1')),
        throwsA(isA<ProductCardValidationException>()),
      );
    });

    test('rejects an empty item list', () {
      expect(
        () => encodePayload(card(items: const [])),
        throwsA(
          isA<ProductCardValidationException>().having(
            (e) => e.message,
            'message',
            contains('at least one product'),
          ),
        ),
      );
    });

    test('rejects more products than the format can index', () {
      expect(
        () => encodePayload(
          card(
            items: [
              for (var i = 0; i <= maxItems; i++)
                ProductCardItem(productId: 'P$i', quantity: 1),
            ],
          ),
        ),
        throwsA(isA<ProductCardValidationException>()),
      );
    });

    test('rejects a quantity outside the stored 16-bit range', () {
      expect(
        () => encodePayload(
          card(items: const [ProductCardItem(productId: 'P1', quantity: -1)]),
        ),
        throwsA(isA<ProductCardValidationException>()),
      );
      expect(
        () => encodePayload(
          card(
            items: const [
              ProductCardItem(productId: 'P1', quantity: maxQuantity + 1),
            ],
          ),
        ),
        throwsA(isA<ProductCardValidationException>()),
      );
    });

    test('encodedSize surfaces the same validation errors', () {
      expect(
        () => encodedSize(card(caseId: '')),
        throwsA(isA<ProductCardValidationException>()),
      );
    });
  });

  group('read validation', () {
    test('detects a flipped data byte via the checksum', () {
      expect(
        () => decodePayload(tamper(encodePayload(card()))),
        throwsA(
          isA<ProductCardDecodingException>().having(
            (e) => e.message,
            'message',
            contains('corrupt'),
          ),
        ),
      );
    });

    test('detects truncation mid-write', () {
      final payload = encodePayload(card());
      expect(
        () => decodePayload(
          Uint8List.fromList(payload.take(payload.length - 6).toList()),
        ),
        throwsA(isA<ProductCardDecodingException>()),
      );
    });

    test('detects trailing garbage after the last item', () {
      // A card with one extra byte before the checksum, re-signed so that
      // only the trailing-data guard can catch it.
      expect(
        () => decodePayload(buildPayload([('P1001', 25)], extra: 1)),
        throwsA(
          isA<ProductCardDecodingException>().having(
            (e) => e.message,
            'message',
            contains('trailing data'),
          ),
        ),
      );
    });

    test('the hand-built reference payload matches the real encoder', () {
      expect(buildPayload([('P1001', 25)]), encodePayload(card()));
    });

    test('rejects a payload that is too short to be a card', () {
      expect(
        () => decodePayload(Uint8List(8)),
        throwsA(isA<ProductCardDecodingException>()),
      );
    });

    test("names another app's data instead of calling it a card", () {
      final foreign = Uint8List(32)..setRange(0, 32, List.filled(32, 0x41));
      expect(
        () => decodePayload(foreign),
        throwsA(
          isA<ProductCardDecodingException>().having(
            (e) => e.message,
            'message',
            contains('another app'),
          ),
        ),
      );
    });

    test('looksLikeProductCard separates our tags from foreign ones', () {
      expect(looksLikeProductCard(encodeMessage(card())), isTrue);
      expect(looksLikeProductCard(emptyMessage()), isFalse);
      expect(looksLikeProductCard(null), isFalse);
      expect(
        looksLikeProductCard(
          NdefMessage(
            records: [
              NdefRecord(
                typeNameFormat: TypeNameFormat.unknown,
                type: Uint8List(0),
                identifier: Uint8List(0),
                payload: Uint8List.fromList(List.filled(20, 0x5a)),
              ),
            ],
          ),
        ),
        isFalse,
      );
    });

    test('an erased tag reads back as no card at all', () {
      expect(
        () => decodeMessage(emptyMessage()),
        throwsA(isA<ProductCardDecodingException>()),
      );
      expect(looksLikeProductCard(emptyMessage()), isFalse);
    });
  });

  group('erase payload', () {
    test('is a well-formed single empty record', () {
      final message = emptyMessage();
      expect(message.records, hasLength(1));
      expect(message.records.single.typeNameFormat, TypeNameFormat.empty);
      expect(message.records.single.payload, isEmpty);
    });

    test('leaves the whole tag free for the next case', () {
      expect(emptyMessage().byteLength, lessThan(8));
    });
  });
}

/// Mirrors the wire format so tests can forge structurally valid payloads.
///
/// [extra] inserts junk bytes between the last item and the checksum.
Uint8List buildPayload(
  List<(String, int)> items, {
  String caseId = 'CASE-2024-018',
  int extra = 0,
}) {
  final body = BytesBuilder()
    ..add('FSIN'.codeUnits)
    ..addByte(2)
    ..addByte(caseId.length)
    ..add(caseId.codeUnits)
    ..addByte(items.length);
  for (final (id, quantity) in items) {
    body
      ..addByte(id.length)
      ..add(id.codeUnits);
    final qty = ByteData(2)..setUint16(0, quantity, Endian.big);
    body.add(qty.buffer.asUint8List());
  }
  body.add(List.filled(extra, 0x00));
  final bytes = body.takeBytes();
  final crc = ByteData(4)..setUint32(0, _crc32(bytes), Endian.big);
  return Uint8List.fromList([...bytes, ...crc.buffer.asUint8List()]);
}

int _crc32(Uint8List bytes) {
  var crc = 0xffffffff;
  for (final b in bytes) {
    crc ^= b;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) == 1 ? (crc >>> 1) ^ 0xedb88320 : crc >>> 1;
    }
  }
  return (crc ^ 0xffffffff) & 0xffffffff;
}
