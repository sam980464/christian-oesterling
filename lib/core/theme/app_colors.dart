import 'package:flutter/material.dart';

/// Central color palette for Music Swap.
abstract final class AppColors {
  // ── Primary actions (buttons, chips, links) ──────────────────────────────
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // ── Scaffold / page backgrounds ──────────────────────────────────────────
  static const Color scaffoldBackground = Color(0xFFF7F8FC);
  static const Color inputBackground = Color(0xFFF1F5FE);
  static const Color inputBorder = Color(0xFFBFDBFE);

  // ── App gradient stops (Pink → Purple → Blue → Teal) ────────────────────
  static const Color gradientPink = Color(0xFFE93A7D);
  static const Color gradientPurple = Color(0xFF6C63FF);
  static const Color gradientBlue = Color(0xFF2196F3);
  static const Color gradientTeal = Color(0xFF26A69A);
  static const Color gradientCyan = Color(0xFF00BCD4);
  static const Color gradientDeepPurple = Color(0xFF9C27B0);

  // ── Auth screen gradient (login / register / forgot-password) ────────────
  static const Color authPink = Color(0xFFC3228E);
  static const Color authDarkPink = Color(0xFFBB1B50);

  // ── Ad / banner gradient ─────────────────────────────────────────────────
  static const Color bannerPurple = Color(0xFFAB47BC);
  static const Color bannerDeepPurple = Color(0xFF7E57C2);

  // ── Platform chip ────────────────────────────────────────────────────────
  static const Color chipPink = Color(0xFFE91E63);
  static const Color chipLightPink = Color(0xFFF48FB1);

  // ── Back-button gradient ─────────────────────────────────────────────────
  static const Color backButtonLight = Color(0xFF4FC3F7);
  static const Color backButtonDark = Color(0xFF0288D1);
}
