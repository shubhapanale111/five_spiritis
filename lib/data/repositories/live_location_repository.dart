import 'package:dio/dio.dart';

import '../../core/network/api_endpoints.dart';
import '../../core/network/dio_client.dart';

LiveLocationRepository resolveLiveLocationRepository() =>
    ApiLiveLocationRepository(DioClient().dio);

abstract class LiveLocationRepository {
  /// PATCHes the caller's current coordinates to the server.
  ///
  /// Body follows the API contract: `{"lat": <double>, "lng": <double>}`.
  Future<void> updateLiveLocation({
    required double latitude,
    required double longitude,
  });
}

class ApiLiveLocationRepository implements LiveLocationRepository {
  final Dio dio;

  ApiLiveLocationRepository(this.dio);

  @override
  Future<void> updateLiveLocation({
    required double latitude,
    required double longitude,
  }) async {
    await dio.patch(
      ApiEndpoints.liveLocation,
      data: {'lat': latitude, 'lng': longitude},
    );
  }
}
