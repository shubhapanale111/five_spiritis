import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/dashboard_model.dart';

DashboardRepository resolveDashboardRepository() =>
    ApiDashboardRepository(DioClient().dio);

abstract class DashboardRepository {
  Future<DashboardModel> getDashboard();
}

class ApiDashboardRepository implements DashboardRepository {
  final Dio dio;
  ApiDashboardRepository(this.dio);

  @override
  Future<DashboardModel> getDashboard() async {
    final response = await dio.get(ApiEndpoints.userDashboard);
    final raw = response.data;
    if (raw is! Map) return const DashboardModel();
    final envelope = Map<String, dynamic>.from(raw);
    final value = envelope['data'];
    final data = value is Map ? Map<String, dynamic>.from(value) : envelope;
    return DashboardModel.fromJson(JsonSource(data));
  }
}
