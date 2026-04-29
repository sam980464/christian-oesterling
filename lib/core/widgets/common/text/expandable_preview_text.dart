import 'package:flutter/material.dart';

class ExpandablePreviewText extends StatefulWidget {
  final String? text;
  final VoidCallback onMorePressed;

  const ExpandablePreviewText({
    super.key,
    required this.text,
    required this.onMorePressed,
  });

  @override
  State<ExpandablePreviewText> createState() => _ExpandablePreviewTextState();
}

class _ExpandablePreviewTextState extends State<ExpandablePreviewText> {
  bool _isOverflowing = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.text ?? "";

    if (text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: const TextStyle(fontSize: 14),
          ),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: constraints.maxWidth);

        _isOverflowing = textPainter.didExceedMaxLines;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            ),

            if (_isOverflowing)
              TextButton(
                onPressed: widget.onMorePressed,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(left: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  "Mehr",
                  style: TextStyle(fontSize: 13),
                ),
              ),
          ],
        );
      },
    );
  }
}