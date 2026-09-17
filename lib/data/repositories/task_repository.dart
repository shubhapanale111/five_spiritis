import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

TaskRepository resolveTaskRepository() => ApiTaskRepository(DioClient().dio);

abstract class TaskRepository {
  Future<Map<String, dynamic>> getCheckoutPendingTasks();
  Future<Map<String, dynamic>> getMyTasks({String? status, int? page, int? limit});
}

class ApiTaskRepository implements TaskRepository {
  final Dio dio;

  ApiTaskRepository(this.dio);

  @override
  Future<Map<String, dynamic>> getCheckoutPendingTasks() async {
    final res = await dio.get(ApiEndpoints.checkoutPendingTasks);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> getMyTasks({
    String? status,
    int? page,
    int? limit,
  }) async {
    final params = <String, dynamic>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;

    final res = await dio.get(ApiEndpoints.myTasks, queryParameters: params);
    return Map<String, dynamic>.from(res.data as Map);
  }
}
