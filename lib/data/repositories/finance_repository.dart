import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/finance/models/finance_models.dart';

FinanceRepository resolveFinanceRepository() =>
    ApiFinanceRepository(DioClient().dio);

abstract class FinanceRepository {
  /// Fetches the current employee's advance/loan requests (newest first).
  Future<List<FinanceRequest>> getMyRequests({String? type, String? status});

  /// Fetches a single request by its server id (`requestId`).
  Future<FinanceRequest> getById(String requestId);

  Future<FinanceRequest> createAdvance({
    required num amount,
    required String reason,
  });

  Future<FinanceRequest> createLoan({
    required num amount,
    required int emiPeriod,
    required String reason,
  });

  /// Cancels a pending request. Returns the updated request.
  Future<FinanceRequest> cancel(String requestId, {required String reason});
}

class ApiFinanceRepository implements FinanceRepository {
  final Dio dio;
  ApiFinanceRepository(this.dio);

  @override
  Future<List<FinanceRequest>> getMyRequests({
    String? type,
    String? status,
  }) async {
    final res = await dio.get(
      ApiEndpoints.salaryRequestsMy(),
      queryParameters: {
        if (type != null && type.isNotEmpty) 'type': type,
        if (status != null && status.isNotEmpty) 'status': status,
        'page': 1,
        'limit': 100,
      },
    );
    final json = _dataObject(res);
    final items = json['items'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map)
          FinanceRequest.fromApi(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<FinanceRequest> getById(String requestId) async {
    final res = await dio.get(ApiEndpoints.salaryRequestById(requestId));
    return FinanceRequest.fromApi(_dataObject(res));
  }

  @override
  Future<FinanceRequest> createAdvance({
    required num amount,
    required String reason,
  }) async {
    final res = await dio.post(
      ApiEndpoints.salaryRequests,
      data: {
        'type': 'advance',
        'amount': amount,
        'reason': reason,
      },
    );
    return FinanceRequest.fromApi(_dataObject(res));
  }

  @override
  Future<FinanceRequest> createLoan({
    required num amount,
    required int emiPeriod,
    required String reason,
  }) async {
    final res = await dio.post(
      ApiEndpoints.salaryRequests,
      data: {
        'type': 'loan',
        'amount': amount,
        'emiPeriod': emiPeriod,
        'reason': reason,
      },
    );
    return FinanceRequest.fromApi(_dataObject(res));
  }

  @override
  Future<FinanceRequest> cancel(
    String requestId, {
    required String reason,
  }) async {
    final res = await dio.post(
      ApiEndpoints.cancelSalaryRequest(requestId),
      data: {'reason': reason},
    );
    return FinanceRequest.fromApi(_dataObject(res));
  }

  /// Unwraps the `data` object from the standard `{ message, data }` response.
  Map<String, dynamic> _dataObject(Response<dynamic> res) {
    final raw = res.data;
    if (raw is! Map) return const {};
    final body = Map<String, dynamic>.from(raw);
    final data = body['data'];
    return data is Map ? Map<String, dynamic>.from(data) : body;
  }
}