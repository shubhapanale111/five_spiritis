import 'package:dio/dio.dart';

import '../../core/base/json_source.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/user_profile_model.dart';

UserRepository resolveUserRepository() => ApiUserRepository(DioClient().dio);

abstract class UserRepository {
  Future<UserProfileModel> getProfile();
  Future<UserProfileModel> updateProfile(Map<String, dynamic> data);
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
        : (data['user'] != null ? Map<String, dynamic>.from(data['user'] as Map) : data);
    return UserProfileModel.fromJson(JsonSource(userData));
  }

  @override
  Future<UserProfileModel> updateProfile(Map<String, dynamic> payload) async {
    final res = await dio.put(ApiEndpoints.userMe, data: payload);
    final data = Map<String, dynamic>.from(res.data as Map);
    final userData = data['data'] != null
        ? Map<String, dynamic>.from(data['data'] as Map)
        : (data['user'] != null ? Map<String, dynamic>.from(data['user'] as Map) : data);
    return UserProfileModel.fromJson(JsonSource(userData));
  }
}
