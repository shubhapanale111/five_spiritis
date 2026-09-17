import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/announcement_model.dart';

AnnouncementRepository resolveAnnouncementRepository() =>
    ApiAnnouncementRepository(DioClient().dio);

abstract class AnnouncementRepository {
  Future<List<AnnouncementModel>> getAnnouncements({
    int? page,
    int? limit,
    String? search,
    String? branchId,
    String? dateFrom,
    String? dateTo,
    String? status,
    bool? active,
  });

  Future<AnnouncementModel> getAnnouncementById(String id);
}

class ApiAnnouncementRepository implements AnnouncementRepository {
  final Dio dio;

  ApiAnnouncementRepository(this.dio);

  @override
  Future<List<AnnouncementModel>> getAnnouncements({
    int? page,
    int? limit,
    String? search,
    String? branchId,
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
    if (dateFrom != null && dateFrom.isNotEmpty) params['dateFrom'] = dateFrom;
    if (dateTo != null && dateTo.isNotEmpty) params['dateTo'] = dateTo;
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (active != null) params['active'] = active.toString();

    final res = await dio.get(ApiEndpoints.announcements, queryParameters: params);
    final rawData = res.data;

    if (rawData is Map) {
      final json = JsonSource(Map<String, dynamic>.from(rawData));
      final dataObj = json.object('data');
      if (dataObj != null) {
        final items = dataObj.list('items');
        if (items.isNotEmpty) {
          return items.map(AnnouncementModel.fromJson).toList();
        }
      }
      final directList = json.list('data');
      if (directList.isNotEmpty) {
        return directList.map(AnnouncementModel.fromJson).toList();
      }
    } else if (rawData is List) {
      return rawData
          .whereType<Map>()
          .map((e) => AnnouncementModel.fromJson(JsonSource(Map<String, dynamic>.from(e))))
          .toList();
    }
    return const [];
  }

  @override
  Future<AnnouncementModel> getAnnouncementById(String id) async {
    final res = await dio.get('${ApiEndpoints.announcements}/$id');
    final rawData = res.data;
    if (rawData is Map) {
      final json = JsonSource(Map<String, dynamic>.from(rawData));
      final dataObj = json.object('data');
      if (dataObj != null) {
        return AnnouncementModel.fromJson(dataObj);
      }
      return AnnouncementModel.fromJson(json);
    }
    throw Exception('Invalid announcement response');
  }
}
