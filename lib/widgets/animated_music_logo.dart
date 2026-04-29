import 'package:flutter/material.dart';

class AnimatedMusicLogo extends StatefulWidget {
  const AnimatedMusicLogo({super.key});

  @override
  State<AnimatedMusicLogo> createState() => _AnimatedMusicLogoState();
}

class _AnimatedMusicLogoState extends State<AnimatedMusicLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // smooth ripple
    )..repeat();

    // 👇 expand more (2.5x instead of 1.5x)
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 2.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _opacityAnimation = Tween<double>(
      begin: 0.4,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
void dispose() {
  _controller.dispose(); // ✅ STOP TICKER FIRST
  super.dispose();
}


  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 🔹 Outer ripple
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 100, // 👈 base size (before scaling)
                height: 100, // 👈 base size
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.blue.withOpacity(_opacityAnimation.value),
                    width: 2,
                  ),
                ),
              ),
            );
          },
        ),

        // 🔹 Inner logo (unchanged)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF2196F3), Color(0xFF00BCD4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.5),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.music_note, size: 36, color: Colors.white),
        ),
      ],
    );
  }
}
