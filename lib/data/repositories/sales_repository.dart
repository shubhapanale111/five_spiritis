import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/sales/models/sale_models.dart';

SalesRepository resolveSalesRepository() => ApiSalesRepository(DioClient().dio);

abstract class SalesRepository {
  Future<Map<String, dynamic>> createSale({
    required List<CartItem> items,
    String? type,
    String? remark,
    String? proofImageUrl,
  });

  Future<List<SaleEntry>> getMySales({
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  });

  Future<SalesStats?> getStats();

  Future<List<Map<String, dynamic>>> getLeaderboard();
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
      'type': type ?? 'Single',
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
  Future<List<SaleEntry>> getMySales({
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
      if (itemsList is List) {
        final entries = <SaleEntry>[];
        for (final item in itemsList) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final saleItems = (map['items'] as List?) ?? [];
            final saleDateStr =
                map['saleDate']?.toString() ??
                map['createdAt']?.toString() ??
                '';
            DateTime dt = DateTime.now();
            try {
              if (saleDateStr.isNotEmpty) dt = DateTime.parse(saleDateStr);
            } catch (_) {}

            final isBranch = map['type']?.toString().toLowerCase() == 'branch';
            final entryType = isBranch
                ? SaleEntryType.branch
                : SaleEntryType.single;
            final totalAmount = (map['totalAmount'] as num?)?.toInt() ?? 0;
            final incentiveAmount =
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
                      incentive: incentiveAmount > 0
                          ? (incentiveAmount ~/ saleItems.length)
                          : 0,
                      dateTime: dt,
                      quantity: (siMap['quantity'] as num?)?.toInt() ?? 1,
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
                  incentive: incentiveAmount,
                  dateTime: dt,
                ),
              );
            }
          }
        }
        return entries;
      }
    }
    return const [];
  }

  @override
  Future<SalesStats?> getStats() async {
    try {
      final res = await dio.get(ApiEndpoints.salesStats);
      final rawData = res.data;
      if (rawData is Map && rawData['data'] is Map) {
        final data = Map<String, dynamic>.from(rawData['data'] as Map);
        final todayAmount = (data['todayAmount'] as num?)?.toInt() ?? 0;
        final todayIncentive = (data['todayIncentive'] as num?)?.toInt() ?? 0;
        final totalAmount = (data['totalAmount'] as num?)?.toInt() ?? 0;
        final totalIncentive = (data['totalIncentive'] as num?)?.toInt() ?? 0;

        return SalesStats(
          individualSale: todayAmount,
          branchSale: totalAmount,
          individualProductsSold: (data['todayCount'] as num?)?.toInt() ?? 0,
          branchProductsSold: (data['totalSalesCount'] as num?)?.toInt() ?? 0,
          individualIncentive: todayIncentive,
          branchIncentive: totalIncentive,
        );
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    try {
      final res = await dio.get(ApiEndpoints.leaderboard);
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
