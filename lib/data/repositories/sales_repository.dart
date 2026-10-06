import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/sales/models/sale_models.dart';

SalesRepository resolveSalesRepository() => ApiSalesRepository(DioClient().dio);

/// Result of `GET /sales/my` — the sale entries for the requested page plus the
/// period totals the API returns alongside them in `data.stats`.
class MySalesResult {
  final List<SaleEntry> entries;
  final SalesStats stats;

  const MySalesResult({required this.entries, this.stats = SalesStats.empty});
}

abstract class SalesRepository {
  Future<Map<String, dynamic>> createSale({
    required List<CartItem> items,
    String? type,
    String? remark,
    String? proofImageUrl,
  });

  Future<MySalesResult> getMySales({
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  });

  Future<List<Map<String, dynamic>>> getLeaderboard({
    String? dateFrom,
    String? dateTo,
  });
}

class ApiSalesRepository implements SalesRepository {
  final Dio dio;

  ApiSalesRepository(this.dio);

  @override
  Future<Map<String, dynamic>> createSale({
    required List<CartItem> items,
    String? type,
    String? remark,
    String? proofImageUrl,
  }) async {
    final payloadItems = items.map((item) {
      return {
        'productId': item.product.id,
        'productName': item.product.name,
        'categoryName': item.product.category,
        'brandName': item.product.brand,
        'quantity': item.qty,
        'price': item.product.price,
      };
    }).toList();

    final body = <String, dynamic>{
      'items': payloadItems,
    };
    if (remark != null && remark.isNotEmpty) {
      body['remark'] = remark;
    }
    if (proofImageUrl != null && proofImageUrl.isNotEmpty) {
      body['proofImageUrl'] = proofImageUrl;
    }

    final res = await dio.post(ApiEndpoints.sales, data: body);
    if (res.data is Map) {
      return Map<String, dynamic>.from(res.data as Map);
    }
    return const {};
  }

  @override
  Future<MySalesResult> getMySales({
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  }) async {
    final params = <String, dynamic>{};
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;
    if (dateFrom != null) params['date_from'] = dateFrom;
    if (dateTo != null) params['date_to'] = dateTo;

    final res = await dio.get(ApiEndpoints.mySales, queryParameters: params);
    final rawData = res.data;
    if (rawData is Map) {
      final data = rawData['data'];
      final itemsList = data is Map ? data['items'] : data;
      var stats = SalesStats.empty;
      if (data is Map) {
        final summary = data['summary'] ?? data['stats'];
        if (summary is Map) {
          stats = SalesStats.fromJson(Map<String, dynamic>.from(summary));
        }
      }
      if (itemsList is List) {
        final entries = <SaleEntry>[];
        for (final item in itemsList) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final saleItems = (map['items'] as List?) ?? [];
            final createdAtStr = map['createdAt']?.toString() ?? '';
            final saleDateStr = map['saleDate']?.toString() ?? '';
            DateTime dt = DateTime.now();
            try {
              // Prefer createdAt (full timestamp) over saleDate (just date)
              final dateToParse = createdAtStr.isNotEmpty ? createdAtStr : saleDateStr;
              if (dateToParse.isNotEmpty) {
                // Handle ISO8601 timestamps like "2026-10-03T11:05:09.893Z"
                final normalized = dateToParse.replaceAll(' ', 'T');
                dt = DateTime.parse(normalized);
              }
            } catch (_) {}

            final isBranch = map['type']?.toString().toLowerCase() == 'branch';
            final entryType = isBranch
                ? SaleEntryType.branch
                : SaleEntryType.individual;
            final totalAmount = (map['totalAmount'] as num?)?.toInt() ?? 0;
            final saleIncentiveAmount =
                (map['incentiveAmount'] as num?)?.toInt() ?? 0;

            if (saleItems.isNotEmpty) {
              for (final si in saleItems) {
                if (si is Map) {
                  final siMap = Map<String, dynamic>.from(si);
                  final product =
                      siMap['product'] ??
                      siMap['productData'] ??
                      siMap['productDetails'] ??
                      siMap['productId'];
                  final productMap = product is Map
                      ? Map<String, dynamic>.from(product)
                      : const <String, dynamic>{};
                  final rawImage =
                      siMap['productImageUrl'] ??
                      siMap['imageUrl'] ??
                      productMap['productImageUrl'] ??
                      productMap['imageUrl'] ??
                      productMap['photoUrl'] ??
                      productMap['profileImageUrl'] ??
                      productMap['image'];
                  final imageUrl = rawImage is Map
                      ? (rawImage['url'] ??
                                rawImage['fileUrl'] ??
                                rawImage['secure_url'])
                            ?.toString()
                      : rawImage?.toString();
                  // Normalize incentiveType to match enum values
                  final rawIncentiveType = siMap['incentiveType']?.toString().trim();
                  String incentiveType;
                  if (rawIncentiveType == null || rawIncentiveType.isEmpty) {
                    incentiveType = '--';
                  } else {
                    // Normalize to Individual/Branch
                    incentiveType = rawIncentiveType.toLowerCase() == 'single'
                        ? 'Individual'
                        : rawIncentiveType;
                  }
                  // Get incentive from item level (totalIncentive)
                  final itemIncentive =
                      (siMap['totalIncentive'] as num?)?.toInt() ?? (siMap['incentiveAmount'] as num?)?.toInt() ?? 0;
                  entries.add(
                    SaleEntry(
                      productName:
                          siMap['productName']?.toString() ?? 'Product',
                      category: siMap['categoryName']?.toString() ?? 'Category',
                      brand: siMap['brandName']?.toString() ?? 'Brand',
                      imageUrl: imageUrl?.trim().isEmpty == true
                          ? null
                          : imageUrl?.trim(),
                      type: entryType,
                      saleAmount:
                          (siMap['total'] as num?)?.toInt() ?? totalAmount,
                      incentive: itemIncentive,
                      dateTime: dt,
                      quantity: (siMap['quantity'] as num?)?.toInt() ?? 1,
                      incentiveType: incentiveType,
                    ),
                  );
                }
              }
            } else {
              entries.add(
                SaleEntry(
                  productName: 'Sale #${map['customId'] ?? ''}',
                  category: 'General',
                  brand: 'Five Spirits',
                  type: entryType,
                  saleAmount: totalAmount,
                  incentive: saleIncentiveAmount,
                  dateTime: dt,
                ),
              );
            }
          }
        }
        return MySalesResult(entries: entries, stats: stats);
      }
    }
    return const MySalesResult(entries: []);
  }

  @override
  Future<List<Map<String, dynamic>>> getLeaderboard({
    String? dateFrom,
    String? dateTo,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (dateFrom != null) params['date_from'] = dateFrom;
      if (dateTo != null) params['date_to'] = dateTo;
      final res = await dio.get(
        ApiEndpoints.leaderboard,
        queryParameters: params,
      );
      final rawData = res.data;
      if (rawData is Map && rawData['data'] is List) {
        final dataList = rawData['data'] as List;
        return dataList.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
