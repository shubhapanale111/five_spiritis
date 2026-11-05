import 'dart:convert';
import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';

/// Represents a scanned or drafted case record with display details.
class NfcCaseRecord {
  final String caseId;
  final String productId;
  final String productName;
  final String? productSize;
  final String? productCode;
  final String? imageUrl;
  final int quantity;
  final DateTime updatedAt;

  const NfcCaseRecord({
    required this.caseId,
    required this.productId,
    required this.productName,
    this.productSize,
    this.productCode,
    this.imageUrl,
    required this.quantity,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'caseId': caseId,
        'productId': productId,
        'productName': productName,
        'productSize': productSize,
        'productCode': productCode,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NfcCaseRecord.fromJson(Map<String, dynamic> json) {
    return NfcCaseRecord(
      caseId: json['caseId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? 'Whisky',
      productSize: json['productSize'] as String?,
      productCode: json['productCode'] as String?,
      imageUrl: json['imageUrl'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  NfcCaseRecord copyWith({
    String? caseId,
    String? productId,
    String? productName,
    String? productSize,
    String? productCode,
    String? imageUrl,
    int? quantity,
    DateTime? updatedAt,
  }) {
    return NfcCaseRecord(
      caseId: caseId ?? this.caseId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productSize: productSize ?? this.productSize,
      productCode: productCode ?? this.productCode,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Local persistence for NFC case records.
abstract final class NfcCaseStorage {
  static List<NfcCaseRecord> getAll() {
    try {
      final raw = CacheHelper.getString(PrefKeys.nfcSavedCases);
      if (raw.isEmpty) {
        // Return default mock case matching design if none saved yet
        return [
          NfcCaseRecord(
            caseId: 'Whisky Case 01',
            productId: 'P000412',
            productName: 'Imperial Blue Whisky',
            productSize: '750 ml',
            productCode: 'P000412',
            imageUrl: null,
            quantity: 10,
            updatedAt: DateTime.now(),
          ),
        ];
      }
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => NfcCaseRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> save(NfcCaseRecord record) async {
    try {
      final cases = getAll().toList();
      cases.removeWhere((c) =>
          c.caseId.trim().toLowerCase() == record.caseId.trim().toLowerCase());
      cases.insert(0, record);
      // Keep up to 50 records
      final limited = cases.take(50).map((c) => c.toJson()).toList();
      await CacheHelper.setString(PrefKeys.nfcSavedCases, jsonEncode(limited));
    } catch (_) {}
  }

  static Future<void> remove(String caseId) async {
    try {
      final cases = getAll().toList();
      cases.removeWhere(
          (c) => c.caseId.trim().toLowerCase() == caseId.trim().toLowerCase());
      final mapped = cases.map((c) => c.toJson()).toList();
      await CacheHelper.setString(PrefKeys.nfcSavedCases, jsonEncode(mapped));
    } catch (_) {}
  }
}

