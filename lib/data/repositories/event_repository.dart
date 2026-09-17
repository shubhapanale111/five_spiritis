import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/event_model.dart';

EventRepository resolveEventRepository() => ApiEventRepository(DioClient().dio);

abstract class EventRepository {
  Future<List<EventModel>> getEvents({
    int? page,
    int? limit,
    String? search,
    String? branchId,
    String? eventType,
    String? dateFrom,
    String? dateTo,
    String? status,
    bool? active,
  });

  Future<EventModel> getEventById(String id);
}

class ApiEventRepository implements EventRepository {
  final Dio dio;

  ApiEventRepository(this.dio);

  @override
  Future<List<EventModel>> getEvents({
    int? page,
    int? limit,
    String? search,
    String? branchId,
    String? eventType,
    String? dateFrom,
    String? dateTo,
    String? status,
    bool? active,
  }) async {
    final params = <String, dynamic>{};
    if (page != null) params['page'] = page;
    if (limit != null) params['limit'] = limit;
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (branchId != null && branchId.isNotEmpty) params['branchId'] = branchId;
    if (eventType != null && eventType.isNotEmpty) params['eventType'] = eventType;
    if (dateFrom != null && dateFrom.isNotEmpty) params['dateFrom'] = dateFrom;
    if (dateTo != null && dateTo.isNotEmpty) params['dateTo'] = dateTo;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (active != null) params['active'] = active.toString();

    final res = await dio.get(ApiEndpoints.events, queryParameters: params);
    final rawData = res.data;

    if (rawData is Map) {
      final json = JsonSource(Map<String, dynamic>.from(rawData));
      final dataObj = json.object('data');
      if (dataObj != null) {
        final items = dataObj.list('items');
        if (items.isNotEmpty) {
          return items.map(EventModel.fromJson).toList();
        }
      }
      final directList = json.list('data');
      if (directList.isNotEmpty) {
        return directList.map(EventModel.fromJson).toList();
      }
    } else if (rawData is List) {
      return rawData
          .whereType<Map>()
          .map((e) => EventModel.fromJson(JsonSource(Map<String, dynamic>.from(e))))
          .toList();
    }
    return const [];
  }

  @override
  Future<EventModel> getEventById(String id) async {
    final res = await dio.get('${ApiEndpoints.events}/$id');
    final rawData = res.data;
    if (rawData is Map) {
      final json = JsonSource(Map<String, dynamic>.from(rawData));
      final dataObj = json.object('data');
      if (dataObj != null) {
        return EventModel.fromJson(dataObj);
      }
      return EventModel.fromJson(json);
    }
    throw Exception('Invalid event response');
  }
}
