import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';

class SeenBadge extends StatelessWidget {
  final bool seen;

  const SeenBadge({super.key, required this.seen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: seen ? Colors.blueAccent : Colors.grey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        seen ? context.l10n.badgeSeen : context.l10n.badgeNew,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
