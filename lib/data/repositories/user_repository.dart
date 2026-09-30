import 'dart:io';
import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/user_profile_model.dart';

UserRepository resolveUserRepository() => ApiUserRepository(DioClient().dio);

abstract class UserRepository {
  Future<UserProfileModel> getProfile();
  Future<UserProfileModel> updateProfile(Map<String, dynamic> data);
  Future<Map<String, String>> uploadProfilePhoto(String filePath);
}

class ApiUserRepository implements UserRepository {
  final Dio dio;

  ApiUserRepository(this.dio);

  @override
  Future<UserProfileModel> getProfile() async {
    final res = await dio.get(ApiEndpoints.userMe);
    final data = Map<String, dynamic>.from(res.data as Map);
    final userData = data['data'] != null
        ? Map<String, dynamic>.from(data['data'] as Map)
        : (data['user'] != null
              ? Map<String, dynamic>.from(data['user'] as Map)
              : data);
    return UserProfileModel.fromJson(JsonSource(userData));
  }

  @override
  Future<UserProfileModel> updateProfile(Map<String, dynamic> payload) async {
    final res = await dio.patch(ApiEndpoints.profileMe, data: payload);
    final data = Map<String, dynamic>.from(res.data as Map);
    final userData = data['data'] != null
        ? Map<String, dynamic>.from(data['data'] as Map)
        : (data['user'] != null
              ? Map<String, dynamic>.from(data['user'] as Map)
              : data);
    return UserProfileModel.fromJson(JsonSource(userData));
  }

  @override
  Future<Map<String, String>> uploadProfilePhoto(String filePath) async {
    try {
      final fileName = filePath.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
        'folder': 'uploads',
        'recordId': '',
      });
      final res = await dio.post(ApiEndpoints.upload, data: formData);
      final response = Map<String, dynamic>.from(res.data as Map);
      final data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'] as Map)
          : response;
      return {
        if (data['fileUrl'] is String) 'url': data['fileUrl'] as String,
        if (data['url'] is String) 'url': data['url'] as String,
        if (data['profileImageUrl'] is String)
          'url': data['profileImageUrl'] as String,
        if (data['fileId'] is String) 'fileId': data['fileId'] as String,
        if (data['id'] is String) 'fileId': data['id'] as String,
        if (data['_id'] is String) 'fileId': data['_id'] as String,
      };
    } on SocketException {
      return {};
    } catch (_) {
      return {};
    }
  }
}
