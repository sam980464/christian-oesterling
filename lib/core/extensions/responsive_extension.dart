import 'package:flutter/material.dart';

enum ScreenSize { mobile, tablet, desktop }

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  ScreenSize get screenSize {
    if (screenWidth < 600) return ScreenSize.mobile;
    if (screenWidth < 1024) return ScreenSize.tablet;
    return ScreenSize.desktop;
  }

  bool get isMobile => screenSize == ScreenSize.mobile;
  bool get isTablet => screenSize == ScreenSize.tablet;
  bool get isDesktop => screenSize == ScreenSize.desktop;

  /// True on tablet or desktop
  bool get isWide => !isMobile;

  /// Centered form card width — 90% on mobile, 400 on tablet, 450 on desktop
  double get formMaxWidth {
    if (isMobile) return screenWidth * 0.9;
    if (isTablet) return 400.0;
    return 450.0;
  }

  /// Content container max width — unconstrained on mobile, 640 on wider screens
  double get contentMaxWidth => isWide ? 640.0 : double.infinity;

  /// Chat message bubble max width — wider on tablet/desktop
  double get bubbleMaxWidth => isWide ? 360.0 : 260.0;
}
