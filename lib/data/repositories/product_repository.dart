import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/sales/models/sale_models.dart';

ProductRepository resolveProductRepository() => ApiProductRepository(DioClient().dio);

abstract class ProductRepository {
  Future<List<SaleProduct>> getProducts({String? search, int? page, int? limit});
}

class ApiProductRepository implements ProductRepository {
  final Dio dio;

  ApiProductRepository(this.dio);

  @override
  Future<List<SaleProduct>> getProducts({String? search, int? page, int? limit}) async {
    final params = <String, dynamic>{
      'active': 'true',
    };
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    final res = await dio.get(ApiEndpoints.products, queryParameters: params);
    final rawData = res.data;
    if (rawData is Map) {
      final data = rawData['data'];
      if (data is Map && data['items'] is List) {
        return (data['items'] as List)
            .whereType<Map>()
            .map((e) => SaleProduct.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => SaleProduct.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return const [];
  }
}
