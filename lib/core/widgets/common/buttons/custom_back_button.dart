import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';

class CustomBackButton extends StatelessWidget {
  final String? label;
  final VoidCallback? onPressed;

  const CustomBackButton({
    super.key,
    this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final action = onPressed ?? () => context.go('/add-content');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF4FC3F7),
                Color(0xFF0288D1),
              ],
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: TextButton.icon(
            onPressed: action,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
            ),
            icon: const Icon(Icons.arrow_back),

            label: Text(
              label ?? context.l10n.backToHome,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}