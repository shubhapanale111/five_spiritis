import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Global connectivity monitor (UnionAI-style).
/// Single shared stream; screens subscribe via BaseScreen.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();
  bool _cached = true;

  /// True when currently online. Emits current state + future changes.
  Stream<bool> get onConnectivityChanged => _controller.stream;

  bool get isOffline => !_cached;
  bool get isOnline => _cached;

  Future<void> init() async {
    _cached = await _resolve();
    _controller.add(_cached);
    _connectivity.onConnectivityChanged.listen((results) async {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online != _cached) {
        _cached = online;
        if (!_controller.isClosed) _controller.add(_cached);
      }
    });
  }

  Future<bool> isOnlineNow() async {
    final online = await _resolve();
    _cached = online;
    return online;
  }

  Future<bool> _resolve() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  void dispose() => _controller.close();
}
