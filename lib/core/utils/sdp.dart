import 'package:flutter/material.dart';

enum ScreenType {
  mobile,
  smallTablet,
  tablet,
  largeTablet,
}

class SDP {
  SDP._();

  static const double _mobileMax = 600;
  static const double _smallTabletMax = 720;
  static const double _tabletMax = 840;

  static double? _cachedFontFactor;
  static double? _cachedSpaceFactor;
  static double? _cachedSizeFactor;
  static double? _cachedIconFactor;
  static double? _cachedRadiusFactor;

  static double get fontFactor {
    assert(_cachedFontFactor != null, 'Call SDP.init(context) at app startup');
    return _cachedFontFactor!;
  }

  static double get spaceFactor {
    assert(_cachedSpaceFactor != null, 'Call SDP.init(context) at app startup');
    return _cachedSpaceFactor!;
  }

  static double get sizeFactor {
    assert(_cachedSizeFactor != null, 'Call SDP.init(context) at app startup');
    return _cachedSizeFactor!;
  }

  static double get iconFactor {
    assert(_cachedIconFactor != null, 'Call SDP.init(context) at app startup');
    return _cachedIconFactor!;
  }

  static double get radiusFactor {
    assert(_cachedRadiusFactor != null, 'Call SDP.init(context) at app startup');
    return _cachedRadiusFactor!;
  }

  static void init(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final type = _screenTypeFromWidth(width);

    _cachedFontFactor = _fontFactor(type);
    _cachedSpaceFactor = _spaceFactor(type);
    _cachedSizeFactor = _sizeFactor(type);
    _cachedIconFactor = _iconFactor(type);
    _cachedRadiusFactor = _radiusFactor(type);

    debugPrint(
      '📱 SDP initialized => '
          'type: $type, '
          'width: ${width.toStringAsFixed(0)}px, '
          'font: $_cachedFontFactor, '
          'space: $_cachedSpaceFactor, '
          'size: $_cachedSizeFactor, '
          'icon: $_cachedIconFactor, '
          'radius: $_cachedRadiusFactor',
    );
  }

  static ScreenType getScreenType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return _screenTypeFromWidth(width);
  }

  static ScreenType _screenTypeFromWidth(double width) {
    return switch (width) {
      < _mobileMax => ScreenType.mobile,
      < _smallTabletMax => ScreenType.smallTablet,
      < _tabletMax => ScreenType.tablet,
      _ => ScreenType.largeTablet,
    };
  }

  static bool isTabletOrWider(BuildContext context) {
    return getScreenType(context).index >= ScreenType.smallTablet.index;
  }
  static double _fontFactor(ScreenType type) => switch (type) {
    ScreenType.mobile => 1.00,
    ScreenType.smallTablet => 1.25,
    ScreenType.tablet => 1.5,
    ScreenType.largeTablet => 1.75,
  };

  static double _spaceFactor(ScreenType type) => switch (type) {
    ScreenType.mobile => 1.00,
    ScreenType.smallTablet => 1.25,
    ScreenType.tablet => 1.5,
    ScreenType.largeTablet => 1.75,
  };

  static double _sizeFactor(ScreenType type) => switch (type) {
    ScreenType.mobile => 1.00,
    ScreenType.smallTablet => 1.25,
    ScreenType.tablet => 1.5,
    ScreenType.largeTablet => 1.75,
  };

  static double _iconFactor(ScreenType type) => switch (type) {
    ScreenType.mobile => 1.00,
    ScreenType.smallTablet => 1.35,
    ScreenType.tablet => 1.5,
    ScreenType.largeTablet => 1.65,
  };

  static double _radiusFactor(ScreenType type) => switch (type) {
    ScreenType.mobile => 1.00,
    ScreenType.smallTablet => 1.25,
    ScreenType.tablet => 1.5,
    ScreenType.largeTablet => 1.75,
  };
}

extension SDPNumExtensions on num {
  double get sdpFont => toDouble() * SDP.fontFactor;
  double get sdpSpace => toDouble() * SDP.spaceFactor;
  double get sdpSize => toDouble() * SDP.sizeFactor;
  double get sdpIcon => toDouble() * SDP.iconFactor;
  double get sdpRadius => toDouble() * SDP.radiusFactor;
}

extension SDPContext on BuildContext {
  ScreenType get screenType => SDP.getScreenType(this);
}
