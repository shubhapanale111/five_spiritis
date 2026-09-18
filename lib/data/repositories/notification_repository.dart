import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/notification_model.dart';

NotificationRepository resolveNotificationRepository() =>
    ApiNotificationRepository(DioClient().dio);

abstract class NotificationRepository {
  Future<List<NotificationModel>> getMyNotifications({
    int page = 1,
    int limit = 100,
  });
}

class ApiNotificationRepository implements NotificationRepository {
  final Dio dio;
  ApiNotificationRepository(this.dio);

  @override
  Future<List<NotificationModel>> getMyNotifications({
    int page = 1,
    int limit = 100,
  }) async {
    final response = await dio.get(
      ApiEndpoints.myNotifications,
      queryParameters: {'page': page, 'limit': limit},
    );
    final raw = response.data;
    if (raw is List) return _parse(raw);
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final data = map['data'];
      if (data is List) return _parse(data);
      if (data is Map && data['items'] is List)
        return _parse(data['items'] as List);
      if (map['items'] is List) return _parse(map['items'] as List);
    }
    return const [];
  }

  List<NotificationModel> _parse(List raw) => raw
      .whereType<Map>()
      .map(
        (item) => NotificationModel.fromJson(
          JsonSource(Map<String, dynamic>.from(item)),
        ),
      )
      .toList();
}
