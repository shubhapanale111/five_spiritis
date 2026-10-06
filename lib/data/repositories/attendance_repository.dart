import 'dart:io';
import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

AttendanceRepository resolveAttendanceRepository() =>
    ApiAttendanceRepository(DioClient().dio);

abstract class AttendanceRepository {
  Future<String?> uploadSelfie(String filePath);

  Future<Map<String, dynamic>> checkIn({
    String? selfieUrl,
    double? latitude,
    double? longitude,
  });

  Future<Map<String, dynamic>> checkOut({
    String? selfieUrl,
    String? reason,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    String? pincode,
  });

  Future<Map<String, dynamic>> getTodayAttendance();

  Future<Map<String, dynamic>> getHistory({
    int page = 1,
    String? dateFrom,
    String? dateTo,
  });
}

class ApiAttendanceRepository implements AttendanceRepository {
  final Dio dio;

  ApiAttendanceRepository(this.dio);

  @override
  Future<String?> uploadSelfie(String filePath) async {
    try {
      final fileName = filePath.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        'folder': 'uploads',
        'recordId': '',
      });
      final res = await dio.post(ApiEndpoints.upload, data: formData);
      final data = Map<String, dynamic>.from(res.data as Map);
      if (data['data'] is Map && data['data']['fileUrl'] is String) {
        return data['data']['fileUrl'] as String;
      } else if (data['fileUrl'] != null) {
        return data['fileUrl'] as String;
      }
      return null;
    } on SocketException {
      return null;
    } catch (_) {
      return null;
    }
  }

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
    String? selfieUrl,
    String? reason,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    String? pincode,
  }) async {
    final body = <String, dynamic>{};
    if (selfieUrl != null && selfieUrl.isNotEmpty) {
      body['selfieUrl'] = selfieUrl;
    }
    final checkoutReason = (reason != null && reason.trim().isNotEmpty)
        ? reason.trim()
        : 'Shift ended';
    body['reason'] = checkoutReason;
    if (latitude != null) {
      body['latitude'] = latitude.toString();
    }
    if (longitude != null) {
      body['longitude'] = longitude.toString();
    }
    if (city != null && city.isNotEmpty) {
      body['city'] = city;
    }
    if (country != null && country.isNotEmpty) {
      body['country'] = country;
    }
    if (pincode != null && pincode.isNotEmpty) {
      body['pincode'] = pincode;
    }

    final res = await dio.post(ApiEndpoints.checkOut, data: body);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> getTodayAttendance() async {
    final res = await dio.get(ApiEndpoints.todayAttendance);
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> getHistory({
    int page = 1,
    String? dateFrom,
    String? dateTo,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': 31};
    if (dateFrom != null) params['date_from'] = dateFrom;
    if (dateTo != null) params['date_to'] = dateTo;
    final res = await dio.get(
      ApiEndpoints.attendancesHistory,
      queryParameters: params,
    );
    return Map<String, dynamic>.from(res.data as Map);
  }
}
