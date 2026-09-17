import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

AttendanceRepository resolveAttendanceRepository() => ApiAttendanceRepository(DioClient().dio);

abstract class AttendanceRepository {
  Future<Map<String, dynamic>> checkIn({
    String? selfieUrl,
    double? latitude,
    double? longitude,
  });

  Future<Map<String, dynamic>> checkOut({
    String? reason,
    double? latitude,
    double? longitude,
  });

  Future<Map<String, dynamic>> getTodayAttendance();
}

class ApiAttendanceRepository implements AttendanceRepository {
  final Dio dio;

  ApiAttendanceRepository(this.dio);

  @override
  Future<Map<String, dynamic>> checkIn({
    String? selfieUrl,
    double? latitude,
    double? longitude,
  }) async {
    final body = <String, dynamic>{};
    if (selfieUrl != null && selfieUrl.isNotEmpty) {
      body['selfieUrl'] = selfieUrl;
    }
    if (latitude != null) {
      body['latitude'] = latitude.toString();
    }
    if (longitude != null) {
      body['longitude'] = longitude.toString();
    }

    final res = await dio.post(ApiEndpoints.checkIn, data: body);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> checkOut({
    String? reason,
    double? latitude,
    double? longitude,
  }) async {
    final body = <String, dynamic>{};
    if (reason != null && reason.isNotEmpty) {
      body['reason'] = reason;
    }
    if (latitude != null) {
      body['latitude'] = latitude.toString();
    }
    if (longitude != null) {
      body['longitude'] = longitude.toString();
    }

    final res = await dio.post(ApiEndpoints.checkOut, data: body);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> getTodayAttendance() async {
    final res = await dio.get(ApiEndpoints.todayAttendance);
    return Map<String, dynamic>.from(res.data as Map);
  }
}
