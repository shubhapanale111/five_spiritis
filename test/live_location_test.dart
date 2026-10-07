import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:five_spirits/core/network/api_endpoints.dart';
import 'package:five_spirits/core/services/live_location_service.dart';
import 'package:five_spirits/data/repositories/live_location_repository.dart';

void main() {
  // Reference point (Pune) from the API contract example.
  const lastLat = 18.5204;
  const lastLng = 73.8567;

  group('LiveLocationService.shouldSendUpdate', () {
    test('first fix after install/login is always sent', () {
      expect(
        LiveLocationService.shouldSendUpdate(
          null,
          null,
          lastLat,
          lastLng,
          LiveLocationService.defaultMinDistanceMeters,
        ),
        isTrue,
      );
    });

    test('movement below the threshold is not sent', () {
      // ~11 m north of the stored position.
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          lastLat + 0.0001,
          lastLng,
          100,
        ),
        isFalse,
      );
    });

    test('movement of at least the threshold is sent', () {
      // ~111 m north of the stored position.
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          lastLat + 0.001,
          lastLng,
          100,
        ),
        isTrue,
      );
    });

    test('threshold is configurable (10 m / 20 m examples)', () {
      const newLat = lastLat + 0.0001; // ~11 m movement
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          newLat,
          lastLng,
          10,
        ),
        isTrue,
      );
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          newLat,
          lastLng,
          20,
        ),
        isFalse,
      );
    });

    test('small hops accumulate against the stored position, not the last fix', () {
      // A ~56 m hop stays below the threshold, so the local store keeps the
      // previous position as the reference point.
      const hopOne = lastLat + 0.0005;
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          hopOne,
          lastLng,
          100,
        ),
        isFalse,
      );

      // Another ~56 m hop — ~111 m total from the stored position — crosses
      // the threshold even though it is only ~56 m from the previous fix.
      const hopTwo = hopOne + 0.0005;
      expect(
        LiveLocationService.shouldSendUpdate(
          lastLat,
          lastLng,
          hopTwo,
          lastLng,
          100,
        ),
        isTrue,
      );
    });
  });

  group('ApiLiveLocationRepository', () {
    test('PATCHes lat/lng to the live-location endpoint', () async {
      final adapter = _CapturingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8000/api/v1'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);

      await ApiLiveLocationRepository(dio).updateLiveLocation(
        latitude: 18.5204,
        longitude: 73.8567,
      );

      final request = adapter.lastRequest!;
      expect(request.method, 'PATCH');
      expect(request.path, ApiEndpoints.liveLocation);
      expect(request.data, {'lat': 18.5204, 'lng': 73.8567});
    });
  });
}

/// Captures the outgoing request instead of hitting the network.
class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"status":"success"}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
