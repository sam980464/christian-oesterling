// lib/core/extensions/snackbar_extension.dart
import 'package:flutter/material.dart';

extension SnackbarExtension on BuildContext {
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 5),
    Color backgroundColor = Colors.black87,
  }) {
    ScaffoldMessenger.of(this).clearSnackBars();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
