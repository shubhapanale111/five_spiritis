import 'package:five_spirits/data/models/notification/fcm_token_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes the FCM registration token using the API contract', () {
    const request = FcmTokenRequest('fcm_registration_token_xyz_123');

    expect(request.toJson(), {
      'fcmToken': 'fcm_registration_token_xyz_123',
    });
  });
}
