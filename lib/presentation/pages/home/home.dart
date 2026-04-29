import 'package:flutter/material.dart';
import 'package:music_swap/widgets/hover_fade_in.dart';
import 'package:music_swap/widgets/music_card_widget.dart';
import 'package:music_swap/widgets/language_switcher_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: LanguageSwitcher(),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE91E63),
              Color(0xFF673AB7),
              Color(0xFF2196F3),
              Color(0xFF00BCD4),
              Color(0xFF4CAF50),
              Color(0xFFFF9800),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(child: HoverFadeIn(child: MusicCard())),
      ),
    );
  }
}
