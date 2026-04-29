import 'package:flutter/material.dart';

class HoverFadeIn extends StatefulWidget {
  final Widget child;
  final double scaleFactor;
  final Duration duration;

  const HoverFadeIn({
    super.key,
    required this.child,
    this.scaleFactor = 1.03, // 3% bigger on hover
    this.duration = const Duration(milliseconds: 250),
  });

  @override
  State<HoverFadeIn> createState() => _HoverFadeInState();
}

class _HoverFadeInState extends State<HoverFadeIn> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        scale: _hovering ? widget.scaleFactor : 1.0,
        duration: widget.duration,
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          opacity: _hovering ? 1.0 : 0.95,
          duration: widget.duration,
          curve: Curves.easeInOut,
          child: AnimatedContainer(
            duration: widget.duration,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              boxShadow: _hovering
                  ? [] // ⛔ no shadow on hover
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        spreadRadius: 4,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
