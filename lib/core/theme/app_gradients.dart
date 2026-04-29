import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Pre-built gradients used across Music Swap pages.
abstract final class AppGradients {
  /// Pink → Purple → Blue → Teal — main page background (swipe, add-content, etc.)
  static const LinearGradient pageBackground = LinearGradient(
    colors: [
      AppColors.gradientPink,
      AppColors.gradientPurple,
      AppColors.gradientBlue,
      AppColors.gradientTeal,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Purple → Blue → Teal — manage pages (vertical, no pink)
  static const LinearGradient manageBackground = LinearGradient(
    colors: [
      AppColors.gradientPurple,
      AppColors.gradientBlue,
      AppColors.gradientTeal,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Deep-purple → Blue → Cyan — chat inbox / chat pages
  static const LinearGradient chatBackground = LinearGradient(
    colors: [
      AppColors.gradientDeepPurple,
      AppColors.gradientBlue,
      AppColors.gradientCyan,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Pink → Dark-pink — login / register / forgot-password screens
  static const LinearGradient auth = LinearGradient(
    colors: [AppColors.authPink, AppColors.authDarkPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Purple → Deep-purple — ad banner default
  static const LinearGradient banner = LinearGradient(
    colors: [AppColors.bannerPurple, AppColors.bannerDeepPurple],
  );

  /// Light-blue → Dark-blue — back button
  static const LinearGradient backButton = LinearGradient(
    colors: [AppColors.backButtonLight, AppColors.backButtonDark],
  );

  /// Blue → Cyan — animated music logo
  static const LinearGradient logo = LinearGradient(
    colors: [AppColors.gradientBlue, AppColors.gradientCyan],
  );

  /// Light-pink → Pink — platform chip default
  static const LinearGradient platformChip = LinearGradient(
    colors: [AppColors.chipLightPink, AppColors.chipPink],
  );
}
