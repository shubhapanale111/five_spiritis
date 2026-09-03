import 'dart:io' show Platform;
import 'package:flutter/material.dart';

class PlatformHelper {
  static bool get isIOS => Platform.isIOS;
  static bool get isAndroid => Platform.isAndroid;

  static bool isIos(BuildContext context) => Theme.of(context).platform == TargetPlatform.iOS || Platform.isIOS;

  static EdgeInsets safeAreaPadding(BuildContext context) {
    // Cutoff Mantra pattern: SafeArea bottom false on iOS
    return EdgeInsets.only(
      top: MediaQuery.of(context).padding.top,
      bottom: Platform.isIOS ? 0 : MediaQuery.of(context).padding.bottom,
    );
  }

  static Widget platformScaffold({
    required BuildContext context,
    required Widget body,
    PreferredSizeWidget? appBar,
    Widget? bottomNav,
  }) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        bottom: Platform.isIOS ? false : true,
        child: body,
      ),
      bottomNavigationBar: bottomNav,
    );
  }
}
