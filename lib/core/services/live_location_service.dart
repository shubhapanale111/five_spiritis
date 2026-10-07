import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/repositories/live_location_repository.dart';
import '../cache/cache_helper.dart';
import '../cache/pref_keys.dart';

/// Foreground live-location tracker.
///
/// Subscribes to the device position stream and PATCHes
/// `/users/me/live-location` only after the user has moved at least
/// [defaultMinDistanceMeters] from the last position the server accepted.
/// The last accepted position is persisted in SharedPreferences (the app's
/// local store), so the threshold survives app restarts — relaunching in the
/// same spot does not hit the API until the user actually moves again.
class LiveLocationService {
  LiveLocationService._();

  static final LiveLocationService instance = LiveLocationService._();

  /// Minimum movement (meters) from the last accepted position before the
  /// API is hit again. Tunable per product need (e.g. 10 / 20 / 100).
  static const double defaultMinDistanceMeters = 100;

  /// Spacing between API hits so GPS jitter never bursts requests.
  static const Duration minSendInterval = Duration(seconds: 10);

  /// Fixes whose accuracy radius exceeds this are treated as GPS noise.
  static const double maxAccuracyRadiusMeters = 100;

  /// OS-level movement filter for the stream. The actual API threshold is
  /// measured against the last *sent* position (from the local store), not
  /// the previous fix, so small hops accumulate until the threshold crosses.
  static const int streamDistanceFilterMeters = 10;

  StreamSubscription<Position>? _subscription;
  Timer? _cooldownTimer;
  double _minDistanceMeters = defaultMinDistanceMeters;
  bool _sending = false;
  Position? _pendingPosition;
  DateTime? _lastSentAt;

  bool get isRunning => _subscription != null;

  /// Idempotent; silently no-ops without a session or location permission
  /// (splash / the GPS dialog handle permission prompts — never this
  /// background service).
  Future<void> start({
    double minDistanceMeters = defaultMinDistanceMeters,
  }) async {
    if (isRunning) return;

    // Without a token the PATCH would 401; there is nothing to report yet.
    if (CacheHelper.getString(PrefKeys.authToken).isEmpty) return;

    final LocationPermission permission;
    try {
      permission = await Geolocator.checkPermission();
    } catch (_) {
      return;
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return;
    }

    _minDistanceMeters = minDistanceMeters;
    _subscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: streamDistanceFilterMeters,
      ),
    ).listen(
      (position) => unawaited(_onPosition(position)),
      // Stream errors (location service toggled off, etc.) must not kill
      // tracking — fixes resume automatically once the service is back.
      onError: (Object _) {},
    );
    debugPrint(
      '[LiveLocation] tracking started (threshold: $_minDistanceMeters m)',
    );
  }

  Future<void> stop() async {
    final subscription = _subscription;
    if (subscription == null) return;
    _subscription = null;
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _pendingPosition = null;
    _sending = false;
    _lastSentAt = null;
    await subscription.cancel();
    debugPrint('[LiveLocation] tracking stopped');
  }

  Future<void> _onPosition(Position position) async {
    // Keep only the newest fix while a send is in flight; it is processed
    // as soon as the current request settles.
    if (_sending) {
      _pendingPosition = position;
      return;
    }

    // A fix this inaccurate cannot prove the user moved.
    if (position.accuracy > maxAccuracyRadiusMeters) return;

    final lastLat = _readDouble(PrefKeys.liveLocationLat);
    final lastLng = _readDouble(PrefKeys.liveLocationLng);
    if (!shouldSendUpdate(
      lastLat,
      lastLng,
      position.latitude,
      position.longitude,
      _minDistanceMeters,
    )) {
      return;
    }

    final lastSentAt = _lastSentAt;
    if (lastSentAt != null &&
        DateTime.now().difference(lastSentAt) < minSendInterval) {
      // Moved far enough but too soon — retry the newest fix after cooling
      // down so the movement is not lost.
      _pendingPosition = position;
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer(minSendInterval, _drainPending);
      return;
    }

    _sending = true;
    try {
      await resolveLiveLocationRepository().updateLiveLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!isRunning) return; // logged out while the request was in flight
      // Persist only after the server accepted the update, so a failed
      // send is retried on the next movement instead of being swallowed.
      await CacheHelper.setString(
        PrefKeys.liveLocationLat,
        position.latitude.toString(),
      );
      await CacheHelper.setString(
        PrefKeys.liveLocationLng,
        position.longitude.toString(),
      );
      _lastSentAt = DateTime.now();
      debugPrint(
        '[LiveLocation] sent ${position.latitude}, ${position.longitude}',
      );
    } catch (_) {
      // Best-effort: keep the previous stored position; the next fix
      // (still beyond the threshold) retries the update.
    } finally {
      _sending = false;
      _drainPending();
    }
  }

  void _drainPending() {
    final pending = _pendingPosition;
    if (pending == null || _sending || !isRunning) return;
    _pendingPosition = null;
    unawaited(_onPosition(pending));
  }

  /// Whether [latitude]/[longitude] moved far enough from the last accepted
  /// position to justify another API hit. A missing last position (first fix
  /// after install/login) always sends.
  static bool shouldSendUpdate(
    double? lastLatitude,
    double? lastLongitude,
    double latitude,
    double longitude,
    double minDistanceMeters,
  ) {
    if (lastLatitude == null || lastLongitude == null) return true;
    final distance = Geolocator.distanceBetween(
      lastLatitude,
      lastLongitude,
      latitude,
      longitude,
    );
    return distance >= minDistanceMeters;
  }

  static double? _readDouble(String key) {
    final raw = CacheHelper.getString(key);
    return raw.isEmpty ? null : double.tryParse(raw);
  }
}
