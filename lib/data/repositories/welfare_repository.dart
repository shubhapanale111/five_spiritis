import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/welfare_model.dart';

WelfareRepository resolveWelfareRepository() =>
    ApiWelfareRepository(DioClient().dio);

abstract class WelfareRepository {
  Future<List<WelfareModel>> getWelfares({
    int page = 1,
    int limit = 100,
    String status = 'ACTIVE',
  });
}

class ApiWelfareRepository implements WelfareRepository {
  final Dio dio;

  ApiWelfareRepository(this.dio);

  @override
  Future<List<WelfareModel>> getWelfares({
    int page = 1,
    int limit = 100,
    String status = 'ACTIVE',
  }) async {
    final res = await dio.get(
      ApiEndpoints.welfares,
      queryParameters: {
        'page': page,
        'limit': limit,
        'status': status,
      },
    );
    final rawData = res.data;
    if (rawData is! Map) return const [];

    final json = JsonSource(Map<String, dynamic>.from(rawData));
    final dataObj = json.object('data');
    if (dataObj == null) return const [];

    return dataObj.list('items').map(WelfareModel.fromJson).toList();
  }
}
