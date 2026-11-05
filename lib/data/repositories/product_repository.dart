import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/sales/models/sale_models.dart';

ProductRepository resolveProductRepository() =>
    ApiProductRepository(DioClient().dio);

abstract class ProductRepository {
  Future<List<SaleProduct>> getProducts({
    String? search,
    int? page,
    int? limit,
  });

  Future<SaleProduct?> getProductByBarcode(String barcodeNo);

  /// Resolves the full product behind an identifier stored on an NFC tag.
  ///
  /// Tags keep only identifiers, so the catalogue is asked for the rest.
  /// Returns null when the product is unknown or the lookup fails.
  Future<SaleProduct?> getProductById(String productId);
}

class ApiProductRepository implements ProductRepository {
  final Dio dio;

  ApiProductRepository(this.dio);

  @override
  Future<List<SaleProduct>> getProducts({
    String? search,
    int? page,
    int? limit,
  }) async {
    final params = <String, dynamic>{'active': 'true'};
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    final res = await dio.get(ApiEndpoints.products, queryParameters: params);
    debugPrint(
      'ApiProductRepository.getProducts - response: ${res.data}',
    );
    final rawData = res.data;
    if (rawData is Map) {
      final data = rawData['data'];
      if (data is Map && (data['items'] is List || data['products'] is List)) {
        final items = data['items'] ?? data['products'];
        return (items as List)
            .whereType<Map>()
            .map((e) => SaleProduct.fromJson(_normalizeProduct(e)))
            .toList();
      } else if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => SaleProduct.fromJson(_normalizeProduct(e)))
            .toList();
      }
      final items = rawData['items'];
      if (items is List) {
        return items
            .whereType<Map>()
            .map((e) => SaleProduct.fromJson(_normalizeProduct(e)))
            .toList();
      }
    }
    return const [];
  }

  @override
  Future<SaleProduct?> getProductByBarcode(String barcodeNo) async {
    final normalized = barcodeNo.trim();
    if (normalized.isEmpty) return null;
    try {
      final res =
          await dio.get('${ApiEndpoints.products}/barcode/$normalized');
      debugPrint(
        'ApiProductRepository.getProductByBarcode - response: ${res.data}',
      );
      final rawData = res.data;
      if (rawData is Map) {
        final data = rawData['data'] ?? rawData;
        if (data is Map) {
          final normalizedItem = _normalizeProduct(data);
          return SaleProduct.fromJson(normalizedItem);
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<SaleProduct?> getProductById(String productId) async {
    final normalized = productId.trim();
    if (normalized.isEmpty) return null;
    try {
      final products = await getProducts(search: normalized, limit: 50);
      for (final product in products) {
        if (product.id == normalized) return product;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Map<String, dynamic> _normalizeProduct(Map item) {
    final outer = Map<String, dynamic>.from(item);
    debugPrint(
      'ApiProductRepository._normalizeProduct - productImageUrl: '
      '${outer['productImageUrl']}, imageUrl: ${outer['imageUrl']}, '
      'photoUrl: ${outer['photoUrl']}, image: ${outer['image']}',
    );
    final nested =
        outer['product'] ?? outer['productData'] ?? outer['productDetails'];
    if (nested is! Map) return outer;

    final product = Map<String, dynamic>.from(nested);
    outer.forEach((key, value) {
      if (value != null &&
          key != 'product' &&
          key != 'productData' &&
          key != 'productDetails') {
        product[key] = value;
      }
    });
    debugPrint(
      'ApiProductRepository._normalizeProduct - merged productImageUrl: '
      '${product['productImageUrl']}, imageUrl: ${product['imageUrl']}',
    );
    return product;
  }
}
