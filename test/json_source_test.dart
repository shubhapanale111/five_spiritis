import 'package:five_spirits/core/base/json_source.dart';
import 'package:five_spirits/data/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('JsonSource coerces types and falls back to typed defaults', () {
    final json = JsonSource({
      'id': 'x',
      'missing': null,
      'count': 3,
      'pi': 3.5,
      'ok': true,
      'items': [{'k': 'v'}],
      'notAList': 'string',
    });
    expect(json.string('id'), 'x');
    expect(json.string('missing'), '');
    expect(json.stringOrNull('missing'), isNull);
    expect(json.stringOrNull('id'), 'x');
    expect(json.integer('count'), 3);
    expect(json.integer('id'), 0);
    expect(json.decimal('pi'), 3.5);
    expect(json.boolean('ok'), true);
    expect(json.boolean('missing'), false);
    expect(json.list('missing'), isEmpty);
    expect(json.list('notAList'), isEmpty);
    expect(json.list('items'), hasLength(1));
    expect(json.list('items').first.string('k'), 'v');
    expect(json.object('missing'), isNull);
    expect(json.objectOrEmpty('missing').map, isEmpty);
  });

  test('UserData/VerifyOtpResponse parse the envelope with no guards', () {
    final res = VerifyOtpResponse.fromJson(JsonSource({
      'success': true,
      'status': 200,
      'message': 'Logged in successfully',
      'data': {
        'accessToken': 'tok',
        'user': {
          '_id': '1',
          'username': 'a',
          'firstName': 'A',
          'mobileNumber': '9',
          'deviceId': 'd',
        },
      },
    }));
    expect(res.isSuccess, true);
    expect(res.accessToken, 'tok');
    expect(res.user.id, '1');
    expect(res.user.fullName, 'A');

    final empty = VerifyOtpResponse.fromJson(const JsonSource({}));
    expect(empty.isSuccess, false);
    expect(empty.accessToken, '');
    expect(empty.user.fullName, '');

    final user = UserData.fromJson(const JsonSource({'_id': '1', 'name': ''}));
    expect(user.id, '1');
    expect(user.mobileNumber, '');

    expect(VerifyOtpResponse.fromJson(JsonSource(res.toJson())).accessToken, 'tok');
  });

  test('verify-otp pin flag comes from the nested user model', () {
    // Real backend payload: /auth/employee/verify-otp nests the flag in user.
    final real = VerifyOtpResponse.fromJson(JsonSource({
      'success': true,
      'status': 200,
      'message': 'Logged in successfully',
      'data': {
        'accessToken': 'tok',
        'user': {
          '_id': 'u1',
          'mobileNumber': '7770025000',
          'isPinSet': true,
          'hasPin': true,
        },
      },
    }));
    expect(real.user.isPinSet, true);
    expect(real.user.hasPin, true);
    expect(real.user.pinConfigured, true);
    expect(real.user.id, 'u1');
    expect(real.user.mobileNumber, '7770025000');

    // hasPin alias alone still counts as pin configured.
    final alias = VerifyOtpResponse.fromJson(JsonSource({
      'success': true,
      'status': 200,
      'message': 'ok',
      'data': {
        'accessToken': 'tok',
        'user': {'_id': 'u2', 'hasPin': true},
      },
    }));
    expect(alias.user.isPinSet, false);
    expect(alias.user.hasPin, true);
    expect(alias.user.pinConfigured, true);

    // No flag anywhere -> not set.
    final none = VerifyOtpResponse.fromJson(const JsonSource({}));
    expect(none.user.isPinSet, false);
    expect(none.user.hasPin, false);
    expect(none.user.pinConfigured, false);
  });

  test('SendOtpResponse parses the real request-otp payload', () {
    final res = SendOtpResponse.fromJson(JsonSource({
      'success': true,
      'status': 200,
      'message': 'otp_generated_success',
      'data': {
        'deviceId': 'FS-1a071403555-ae548e',
        'deviceID': 'FS-1a071403555-ae548e',
        'mobileNumber': '7770025000',
        'userName': 'nidhi_agarwal_5000',
        'username': 'nidhi_agarwal_5000',
        'otp': '4027',
        'otpExpiresAt': '2026-09-05T12:11:24.982Z',
      },
      'timestamp': '2026-09-05T12:01:25.017Z',
      'path': '/api/v1/auth/employee/request-otp',
    }));
    expect(res.isSuccess, true);
    expect(res.message, 'otp_generated_success');
    expect(res.deviceId, 'FS-1a071403555-ae548e');
    expect(res.mobileNumber, '7770025000');
    expect(res.username, 'nidhi_agarwal_5000');
    expect(res.otp, '4027');
    expect(res.otpExpiresAt, '2026-09-05T12:11:24.982Z');

    // Alias-only payload still parses via the fallback chains.
    final alias = SendOtpResponse.fromJson(JsonSource({
      'success': true,
      'status': 200,
      'message': 'otp_generated_success',
      'data': {'deviceID': 'd2', 'userName': 'u2'},
    }));
    expect(alias.deviceId, 'd2');
    expect(alias.username, 'u2');
    expect(alias.otp, '');
  });
}