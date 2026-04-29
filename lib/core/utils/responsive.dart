import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1024;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1024;

  static double maxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 900;
    if (isTablet(context)) return 700;
    return double.infinity;
  }

  static double cardImageHeight(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return h < 700 ? 150 : 180;
  }

  static double titleSize(BuildContext context) =>
      isMobile(context) ? 14 : 16;

  static double bodySize(BuildContext context) =>
      isMobile(context) ? 12 : 14;

  static double padding(BuildContext context) =>
      isMobile(context) ? 10 : 12;
}
