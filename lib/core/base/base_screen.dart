import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../network/connectivity_service.dart';
import '../utils/sdp.dart';
import '../constants/app_strings.dart';

mixin BaseScreen<T extends StatefulWidget> on State<T> {
  bool get isOfflineBannerEnabled => true;

  bool _offline = false;
  StreamSubscription<bool>? _sub;

  void onInit() {}
  void onDispose() {}
  void onResumed() {}
  void onPaused() {}

  @override
  void initState() {
    super.initState();
    _offline = ConnectivityService.instance.isOffline;
    _sub = ConnectivityService.instance.onConnectivityChanged.listen((online) {
      if (!mounted) return;
      setState(() => _offline = !online);
    });
    WidgetsBinding.instance.addObserver(_LifecycleObserver(
      onResumed: () {
        ConnectivityService.instance.isOnlineNow();
        if (mounted) onResumed();
      },
      onPaused: () {
        if (mounted) onPaused();
      },
    ));
    onInit();
  }

  @override
  void dispose() {
    _sub?.cancel();
    onDispose();
    super.dispose();
  }

  Widget buildOfflineBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 6.sdpSpace),
      color: AppColors.error,
      child: Text(
        'No internet connection',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12.sdpFont,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget withScaffold({
    required String title,
    required Widget body,
    List<Widget>? actions,
    Widget? bottomNav,
    bool showAppBar = true,
  }) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
          children: [
            if (isOfflineBannerEnabled && _offline) buildOfflineBanner(),
            Expanded(child: body),
          ],
        ),
      ),
      bottomNavigationBar: bottomNav != null
          ? SafeArea(top: false, bottom: Platform.isIOS ? false : true, child: bottomNav)
          : null,
    );
  }

  // Direct helper for any screen without mixin - same pattern top:false, bottom Platform.isIOS ? false : true
  static Widget appScaffold({required Widget body, Widget? bottomNav, Color? bg}) {
    return Scaffold(
      backgroundColor: bg ?? AppColors.scaffold,
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: body,
      ),
      bottomNavigationBar: bottomNav != null
          ? SafeArea(top: false, bottom: Platform.isIOS ? false : true, child: bottomNav)
          : null,
    );
  }

  void showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.textDark,
      ),
    );
  }

  void showSuccessDialog({
    required String title,
    required String message,
    String buttonText = AppStrings.continueText,
    VoidCallback? onPressed,
  }) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.sdpRadius),
        ),
        title: Text(
          title,
          style: TextStyle(fontSize: 18.sdpFont, fontWeight: FontWeight.w600),
        ),
        content: Text(
          message,
          style: TextStyle(fontSize: 14.sdpFont, color: AppColors.textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onPressed?.call();
            },
            child: Text(
              buttonText,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

typedef StreamSubscriptionConnectivity = void Function();

class _LifecycleObserver extends WidgetsBindingObserver {
  final VoidCallback onResumed;
  final VoidCallback onPaused;
  _LifecycleObserver({required this.onResumed, required this.onPaused});

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResumed();
    if (state == AppLifecycleState.paused) onPaused();
  }
}