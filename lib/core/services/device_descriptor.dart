import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Cached device + app metadata that the login endpoints need alongside
/// `deviceId`: friendly name ("Realme 8s 5G"), type ("Android"), OS version
/// ("Android 13"), brand, model code and app version/build.
///
/// Read once and reused — device info doesn't change during a session, and
/// hitting the platform channel on every login step is wasteful. Any failure
/// (unsupported platform, permission issue, plugin init error) resolves to
/// [DeviceInfoSnapshot.unknown] so a login request never blocks on discovery.
class DeviceDescriptor {
  DeviceDescriptor._();

  static final DeviceDescriptor instance = DeviceDescriptor._();

  DeviceInfoSnapshot? _cached;

  Future<DeviceInfoSnapshot> current() async {
    final cached = _cached;
    if (cached != null) return cached;
    DeviceInfoSnapshot snapshot;
    try {
      snapshot = await _read();
    } catch (error) {
      debugPrint('[DeviceDescriptor] read failed: $error');
      snapshot = DeviceInfoSnapshot.unknown;
    }
    _cached = snapshot;
    return snapshot;
  }

  Future<DeviceInfoSnapshot> _read() async {
    final plugin = DeviceInfoPlugin();
    final package = await PackageInfo.fromPlatform();

    var type = '';
    var brand = '';
    var model = '';
    var name = '';
    var os = '';

    if (kIsWeb) {
      type = 'Web';
      name = 'Browser';
    } else if (Platform.isAndroid) {
      final android = await plugin.androidInfo;
      type = 'Android';
      brand = android.brand;
      model = android.model;
      // `model` on Realme / Xiaomi / Samsung is the marketing name ("Realme 8s 5G"),
      // which is what the user asked to display. If it happens to be empty on a
      // quirky ROM, fall back to brand + coding model so the field is never blank.
      name = model.isNotEmpty
          ? model
          : [brand, android.id].where((v) => v.isNotEmpty).join(' ');
      os = 'Android ${android.version.release}';
    } else if (Platform.isIOS) {
      final ios = await plugin.iosInfo;
      type = 'iOS';
      brand = 'Apple';
      name = ios.name; // "iPhone", "iPad"
      model = ios.utsname.machine; // "iPhone15,2"
      os = '${ios.systemName} ${ios.systemVersion}';
    }

    return DeviceInfoSnapshot(
      deviceName: name,
      deviceModel: model,
      deviceBrand: brand,
      deviceType: type,
      osVersion: os,
      appVersion: package.version,
      appBuild: package.buildNumber,
    );
  }
}

/// Immutable value object produced by [DeviceDescriptor].
/// Empty fields are omitted from [toPayload] so we never send `""` to the API.
class DeviceInfoSnapshot {
  final String deviceName; // "Realme 8s 5G" / "iPhone"
  final String deviceModel; // raw model / machine code
  final String deviceBrand; // "realme", "Apple"
  final String deviceType; // "Android" / "iOS"
  final String osVersion; // "Android 13" / "iOS 17.5"
  final String appVersion; // "1.0.0"
  final String appBuild; // "1"

  const DeviceInfoSnapshot({
    required this.deviceName,
    required this.deviceModel,
    required this.deviceBrand,
    required this.deviceType,
    required this.osVersion,
    required this.appVersion,
    required this.appBuild,
  });

  static const unknown = DeviceInfoSnapshot(
    deviceName: '',
    deviceModel: '',
    deviceBrand: '',
    deviceType: '',
    osVersion: '',
    appVersion: '',
    appBuild: '',
  );

  /// Compact human-readable summary sent as the single `deviceDetails` field
  /// on every login request. Shape:
  ///   `Android Realme 8s 5G · Android 13 · App 1.0.0+1`
  ///   `iOS iPhone · iPhone15,2 · iOS 17.5 · App 1.0.0+1`
  /// Empty segments are dropped so a partially unavailable snapshot never
  /// produces stray separators.
  String get deviceDetails {
    final brandPart = deviceBrand.isNotEmpty &&
            !deviceName.toLowerCase().contains(deviceBrand.toLowerCase())
        ? deviceBrand
        : '';
    final modelPart = deviceModel.isNotEmpty && deviceModel != deviceName
        ? deviceModel
        : '';
    final appPart = appVersion.isEmpty
        ? ''
        : 'App $appVersion${appBuild.isEmpty ? '' : '+$appBuild'}';
    final segments = <String>[
      [deviceType, brandPart, deviceName].where((p) => p.trim().isNotEmpty).join(' '),
      if (modelPart.isNotEmpty) modelPart,
      osVersion,
      appPart,
    ].where((p) => p.trim().isNotEmpty).join(' · ');
    return segments.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Map merged directly into the login request JSON body.
  /// The backend contract is a single `deviceDetails` string, so we intentionally
  /// omit the individual fields — sending them alongside would duplicate data
  /// the server has no schema for.
  Map<String, dynamic> toPayload() {
    final details = deviceDetails;
    return details.isEmpty ? const {} : {'deviceDetails': details};
  }
}
