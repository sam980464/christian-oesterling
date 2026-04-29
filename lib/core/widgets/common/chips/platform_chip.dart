import 'package:flutter/material.dart';

class PlatformChip extends StatelessWidget {
  final String label;
  final List<Color>? gradient;

  const PlatformChip({
    super.key,
    required this.label,
    this.gradient,
    
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient ??
              const [
                Color(0xFFF48FB1),
                Color(0xFFE91E63),
              ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
