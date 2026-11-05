import 'dart:convert';
import 'dart:typed_data';

import 'package:nfc_manager/ndef_record.dart';

/// A single product entry stored on an NFC inventory tag.
class ProductCardItem {
  final String productId;
  final int quantity;
  const ProductCardItem({required this.productId, required this.quantity});

  @override
  bool operator ==(Object other) =>
      other is ProductCardItem &&
      other.productId == productId &&
      other.quantity == quantity;

  @override
  int get hashCode => Object.hash(productId, quantity);

  @override
  String toString() => '$productId x$quantity';
}

/// The logical contents of one NFC inventory tag: a case holding products.
///
/// Only identifiers and quantities are kept; the human readable product data
/// (name, brand, price, image) is always re-fetched from the backend.
class NfcProductCard {
  final String caseId;
  final List<ProductCardItem> items;

  const NfcProductCard({required this.caseId, required this.items});

  /// Structural equality, used to confirm a write by comparing the read-back.
  bool sameContentAs(NfcProductCard other) =>
      other.caseId == caseId && _sameItems(other.items, items);

  @override
  bool operator ==(Object other) =>
      other is NfcProductCard && sameContentAs(other);

  @override
  int get hashCode => Object.hash(caseId, Object.hashAll(items));
}

/// Raised when a card cannot be encoded because it is structurally invalid.
class ProductCardValidationException implements Exception {
  final String message;
  const ProductCardValidationException(this.message);
  @override
  String toString() => message;
}

/// Raised when tag contents cannot be decoded into a card.
class ProductCardDecodingException implements Exception {
  final String message;
  const ProductCardDecodingException(this.message);
  @override
  String toString() => message;
}

/// Wire-format constants for the `FSIN` (Five Spirits INventory) payload.
///
/// A tag is a MIFARE/NTAG Type 2 NDEF tag, so every byte of the payload also
/// costs 4 bytes of tag pages. Identifiers are therefore length-prefixed
/// ASCII instead of JSON.
const _magic = [0x46, 0x53, 0x49, 0x4e]; // "FSIN"
const _formatVersion = 2;
const _headerBytes = 6; // magic(4) + version(1) + caseIdLength(1)
const _crcBytes = 4;

// Smallest encodable card: header, a 1-character case ID, one minimal item
// (length byte + 1 ID byte + 2 quantity bytes) and the trailing checksum.
const _minPayloadBytes = _headerBytes + 1 + 1 + 4 + _crcBytes;

const maxCaseIdLength = 40;
const maxProductIdLength = 40;
const maxQuantity = 65535;
const maxItems = 12;
const nfcMimeType = 'application/x-fsin';

/// Encodes [card] into the private payload carried by a single NDEF record.
///
/// Throws [ProductCardValidationException] when the card does not fit the
/// format rather than when it does not fit a specific tag; use
/// [encodedSize] plus the tag's reported capacity for the latter check.
Uint8List encodePayload(NfcProductCard card) {
  final caseId = _asciiBytes(card.caseId, 'Case ID', maxCaseIdLength);
  if (card.items.isEmpty) {
    throw const ProductCardValidationException(
      'Add at least one product before writing the tag.',
    );
  }
  if (card.items.length > maxItems) {
    throw ProductCardValidationException(
      'A tag holds at most $maxItems products, not ${card.items.length}.',
    );
  }

  final body = BytesBuilder(copy: false);
  body.add(_magic);
  body.addByte(_formatVersion);
  body.addByte(caseId.length);
  body.add(caseId);
  body.addByte(card.items.length);
  for (final item in card.items) {
    final id = _asciiBytes(item.productId, 'Product ID', maxProductIdLength);
    if (item.quantity < 0 || item.quantity > maxQuantity) {
      throw ProductCardValidationException(
        'Quantity for ${item.productId} must be between 0 and $maxQuantity.',
      );
    }
    body.addByte(id.length);
    body.add(id);
    final qty = ByteData(2)..setUint16(0, item.quantity, Endian.big);
    body.add(qty.buffer.asUint8List());
  }

  final payload = body.takeBytes();
  final checksum = ByteData(_crcBytes)
    ..setUint32(0, _crc32(payload, payload.length), Endian.big);
  body.add(payload);
  body.add(checksum.buffer.asUint8List());
  return body.toBytes();
}

/// Decodes the private payload written by [encodePayload].
///
/// Throws [ProductCardDecodingException] for foreign, truncated or corrupt
/// payloads; the CRC makes silent bit rot detectable instead of tolerated.
NfcProductCard decodePayload(Uint8List data) {
  if (data.length < _minPayloadBytes) {
    throw const ProductCardDecodingException(
      'This tag does not hold a Five Spirits inventory case.',
    );
  }
  for (var i = 0; i < 4; i++) {
    if (data[i] != _magic[i]) {
      throw const ProductCardDecodingException(
        'This tag holds data from another app or an old format. '
        'Erase it before reusing it.',
      );
    }
  }
  if (data[4] != _formatVersion) {
    throw const ProductCardDecodingException(
      'This tag uses a newer card format. Update the app to read it.',
    );
  }
  final bodyLength = data.length - _crcBytes;
  final expectedCrc = ByteData.sublistView(
    data,
    bodyLength,
  ).getUint32(0, Endian.big);
  if (_crc32(data, bodyLength) != expectedCrc) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: its checksum does not match. Erase and rewrite it.',
    );
  }

  final caseIdLength = data[5];
  var cursor = _headerBytes;
  if (caseIdLength == 0 || cursor + caseIdLength > bodyLength) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: the case ID length is invalid.',
    );
  }
  final caseId = _readAscii(data, cursor, caseIdLength, bodyLength);
  cursor += caseIdLength;
  if (cursor >= bodyLength) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: the item count is missing.',
    );
  }
  final itemCount = data[cursor];
  cursor += 1;
  if (itemCount == 0 || itemCount > maxItems) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: the item count is out of range.',
    );
  }

  final items = <ProductCardItem>[];
  for (var i = 0; i < itemCount; i++) {
    if (cursor + 1 + 2 > bodyLength) {
      throw const ProductCardDecodingException(
        'This tag is corrupt: an item is truncated.',
      );
    }
    final idLength = data[cursor];
    cursor += 1;
    if (idLength == 0 || cursor + idLength + 2 > bodyLength) {
      throw const ProductCardDecodingException(
        'This tag is corrupt: an item ID length is invalid.',
      );
    }
    final productId = _readAscii(data, cursor, idLength, bodyLength);
    cursor += idLength;
    final quantity = ByteData.sublistView(
      data,
      cursor,
    ).getUint16(0, Endian.big);
    cursor += 2;
    items.add(ProductCardItem(productId: productId, quantity: quantity));
  }
  if (cursor != bodyLength) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: unexpected trailing data.',
    );
  }
  return NfcProductCard(caseId: caseId, items: items);
}

/// Builds the single NDEF record carrying [card].
///
/// The MIME type lets Android route Five Spirits tags directly to this app
/// when it is backgrounded or not running. The payload magic still identifies
/// the card for decoding and keeps older untyped records compatible.
NdefRecord encodeRecord(NfcProductCard card) => NdefRecord(
  typeNameFormat: TypeNameFormat.media,
  type: Uint8List.fromList(utf8.encode(nfcMimeType)),
  identifier: Uint8List(0),
  payload: encodePayload(card),
);

/// Builds the full NDEF message to write to a tag.
NdefMessage encodeMessage(NfcProductCard card) =>
    NdefMessage(records: [encodeRecord(card)]);

/// The exact number of tag bytes [card] occupies once written.
///
/// Matches what Android reports against `Ndef.getMaxSize()`, so it is the
/// value to compare with a tag's real capacity — never the advertised size.
int encodedSize(NfcProductCard card) {
  try {
    return encodeMessage(card).byteLength;
  } on ProductCardValidationException {
    rethrow;
  } on FormatException catch (e) {
    throw ProductCardValidationException(e.message);
  }
}

/// Whether a read-back message carries a Five Spirits inventory case.
bool looksLikeProductCard(NdefMessage? message) {
  final records = message?.records;
  if (records == null || records.isEmpty) return false;
  for (final record in records) {
    final payload = record.payload;
    if (payload.length >= _magic.length) {
      var isMatch = true;
      for (var i = 0; i < _magic.length; i++) {
        if (payload[i] != _magic[i]) {
          isMatch = false;
          break;
        }
      }
      if (isMatch) return true;
    }
  }
  return false;
}

/// Decodes a read-back NDEF message into a card.
NfcProductCard decodeMessage(NdefMessage message) {
  final records = message.records;
  if (records.isEmpty) {
    throw const ProductCardDecodingException('This tag is empty.');
  }
  for (final record in records) {
    final payload = record.payload;
    if (payload.length >= _magic.length) {
      var isMatch = true;
      for (var i = 0; i < _magic.length; i++) {
        if (payload[i] != _magic[i]) {
          isMatch = false;
          break;
        }
      }
      if (isMatch) {
        return decodePayload(payload);
      }
    }
  }
  throw const ProductCardDecodingException(
    'This tag holds data from another app or an old format. '
    'Erase it before reusing it.',
  );
}

/// The NDEF message that clears a tag so it can be reused.
///
/// A single TNF_EMPTY record is the minimal well-formed message: it keeps the
/// tag NDEF-formatted and writable, unlike re-formatting or locking it.
NdefMessage emptyMessage() => NdefMessage(
  records: [
    NdefRecord(
      typeNameFormat: TypeNameFormat.empty,
      type: Uint8List(0),
      identifier: Uint8List(0),
      payload: Uint8List(0),
    ),
  ],
);

/// Renders a tag serial the way NFC tooling prints it: uppercase, unspaced.
String hex(Uint8List bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

Uint8List _asciiBytes(String value, String label, int maxLength) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw ProductCardValidationException('$label is required.');
  }
  if (trimmed.length > maxLength) {
    throw ProductCardValidationException(
      '$label must be $maxLength characters or fewer.',
    );
  }
  if (!RegExp(r'^[ -~]+$').hasMatch(trimmed)) {
    throw ProductCardValidationException(
      '$label may only contain letters, digits and symbols.',
    );
  }
  return Uint8List.fromList(latin1.encode(trimmed));
}

String _readAscii(Uint8List data, int start, int length, int limit) {
  if (start + length > limit) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: a field runs past the end of the payload.',
    );
  }
  final text = latin1.decode(data.sublist(start, start + length));
  if (!RegExp(r'^[ -~]+$').hasMatch(text)) {
    throw const ProductCardDecodingException(
      'This tag is corrupt: a field holds unsupported characters.',
    );
  }
  return text;
}

int _crc32(Uint8List bytes, int length) {
  var crc = 0xffffffff;
  for (var i = 0; i < length; i++) {
    crc ^= bytes[i];
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) == 1 ? (crc >>> 1) ^ 0xedb88320 : crc >>> 1;
    }
  }
  return (crc ^ 0xffffffff) & 0xffffffff;
}

bool _sameItems(List<ProductCardItem> a, List<ProductCardItem> b) =>
    a.length == b.length &&
    List.generate(a.length, (i) => a[i] == b[i]).every((v) => v);
