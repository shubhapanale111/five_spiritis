import 'dart:io';
import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../features/tasks/models/task_models.dart';

TaskRepository resolveTaskRepository() => ApiTaskRepository(DioClient().dio);

abstract class TaskRepository {
  Future<String?> uploadFile(String filePath);
  Future<Map<String, dynamic>> getCheckoutPendingTasks();
  Future<Map<String, dynamic>> getMyTasks({
    String? status,
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  });
  Future<TaskListResult> getMyTaskAssignments({
    String? status,
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  });
  Future<TaskAssignment?> getTaskById(String id);
  Future<Map<String, dynamic>> submitTaskProof(
    String id, {
    String? photoUrl,
    String? videoUrl,
    String? remark,
  });
}

class ApiTaskRepository implements TaskRepository {
  final Dio dio;

  ApiTaskRepository(this.dio);

  @override
  Future<String?> uploadFile(String filePath) async {
    try {
      final fileName = filePath.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        'folder': 'uploads',
        'recordId': '',
      });
      final response = await dio.post(ApiEndpoints.upload, data: formData);
      final envelope = response.data;
      if (envelope is! Map) return null;
      final data = envelope['data'];
      if (data is Map && data['fileUrl'] is String) {
        return data['fileUrl'] as String;
      }
      return envelope['fileUrl'] is String ? envelope['fileUrl'] as String : null;
    } on SocketException {
      // Network error - return null so caller can handle gracefully
      return null;
    } catch (_) {
      // All other network errors
      return null;
    }
  }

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
    String? dateFrom,
    String? dateTo,
  }) async {
    final params = <String, dynamic>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;
    if (dateFrom != null) params['date_from'] = dateFrom;
    if (dateTo != null) params['date_to'] = dateTo;

    final res = await dio.get(ApiEndpoints.myTasks, queryParameters: params);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<TaskListResult> getMyTaskAssignments({
    String? status,
    int? page,
    int? limit,
    String? dateFrom,
    String? dateTo,
  }) async {
    final res = await getMyTasks(
      status: status,
      page: page,
      limit: limit ?? 50,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
    final data = res['data'];
    if (data is Map) {
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((e) => TaskAssignment.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const <TaskAssignment>[];
      final rawSummary = data['summary'];
      final summary = rawSummary is Map
          ? TaskSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : TaskSummary.empty;
      return TaskListResult(items: items, summary: summary);
    }
    if (data is List) {
      // Legacy bare-list shape: no summary block returned by the API.
      final items = data
          .whereType<Map>()
          .map((e) => TaskAssignment.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return TaskListResult(items: items, summary: TaskSummary.empty);
    }
    return TaskListResult.empty;
  }

  @override
  Future<TaskAssignment?> getTaskById(String id) async {
    try {
      final res = await dio.get('/tasks/$id');
      final data = res.data;
      if (data is Map) {
        final taskData = data['data'] ?? data;
        if (taskData is Map) {
          return TaskAssignment.fromJson(Map<String, dynamic>.from(taskData));
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<Map<String, dynamic>> submitTaskProof(
    String id, {
    String? photoUrl,
    String? videoUrl,
    String? remark,
  }) async {
    final body = <String, dynamic>{};
    if (photoUrl != null && photoUrl.isNotEmpty) body['photoUrl'] = photoUrl;
    if (videoUrl != null && videoUrl.isNotEmpty) body['videoUrl'] = videoUrl;
    if (remark != null && remark.isNotEmpty) body['remark'] = remark;

    final res = await dio.post('/tasks/$id/submit', data: body);
    return Map<String, dynamic>.from(res.data as Map);
  }
}
