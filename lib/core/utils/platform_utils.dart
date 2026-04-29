import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Platform utilities for Flutter Web + Mobile
class PlatformUtils {
  /// Flutter Web
  static bool get isWeb => kIsWeb;

  /// Android platform (works for Web + App)
  static bool get isAndroid =>
      defaultTargetPlatform == TargetPlatform.android;

  /// iOS platform
  static bool get isIOS =>
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Android Chrome Web (this is the problematic platform)
  ///
  /// ✔ Flutter Web
  /// ✔ Running on Android
  ///
  /// This reliably identifies Chrome Mobile / Android WebView
  static bool get isAndroidChromeWeb =>
      kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Should we use virtual keyboard?
  ///
  /// Centralized rule so you can change later easily
  static bool get useVirtualKeyboard =>
      isAndroidChromeWeb;
}
