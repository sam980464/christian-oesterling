import 'package:flutter/material.dart';

class HoverWidth extends StatefulWidget {
  final Widget child;
  final double width;
  final double hoverFactor;
  final Duration duration;

  const HoverWidth({
    super.key,
    required this.child,
    required this.width,
    this.hoverFactor = 1.03, // increase width by 3%
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  State<HoverWidth> createState() => _HoverWidthState();
}

class _HoverWidthState extends State<HoverWidth> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: widget.duration,
        curve: Curves.easeInOut,
        width: _hovering
            ? widget.width * widget.hoverFactor
            : widget.width, // ⬅️ expand width only
        child: widget.child,
      ),
    );
  }
}
