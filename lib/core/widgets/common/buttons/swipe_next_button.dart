import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';

class SwipeNextButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const SwipeNextButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 360;
    final iconSize = isSmall ? 18.0 : 20.0;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? 12 : 20,
          vertical: isSmall ? 10 : 14,
        ),
        shape: const StadiumBorder(),
        side: const BorderSide(color: Colors.grey),
        elevation: 2,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown, // 🔥 prevents overflow
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.remove_red_eye, color: Colors.blue, size: iconSize),
            SizedBox(width: isSmall ? 4 : 6),
            Text(
              context.l10n.swipeNext,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            SizedBox(width: isSmall ? 4 : 6),
            Icon(Icons.arrow_forward, size: iconSize),
          ],
        ),
      ),
    );
  }
}
