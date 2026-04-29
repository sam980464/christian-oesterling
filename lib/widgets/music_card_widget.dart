import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:music_swap/l10n/app_localizations.dart';
import 'package:music_swap/widgets/animated_music_logo.dart';
import 'package:music_swap/widgets/hover_width.dart';

class MusicCard extends StatelessWidget {
  const MusicCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!; // 🔹 localizations instance

    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25), // glassmorphic effect
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AnimatedMusicLogo(),

          const SizedBox(height: 24),

          Text(
            "MusicMarket",
            style: TextStyle(
              fontSize: 40,
              fontFamily: "Nunito",
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [
                    Color(0xFFC3228E), // #c3228e
                    Color(0xFFBB1B50), // #bb1b50
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  transform: GradientRotation(135 * 3.1416 / 180), // 135deg
                ).createShader(Rect.fromLTWH(0, 0, 200, 70)),
              shadows: const [
                Shadow(
                  offset: Offset(1, 1),
                  blurRadius: 2,
                  color: Color.fromRGBO(255, 255, 255, 0.8),
                ),
                Shadow(
                  offset: Offset(0, 0),
                  blurRadius: 4,
                  color: Color.fromRGBO(255, 255, 255, 0.5),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 🔹 Subtitle
          Text(
            t.tagline, // ✅ localized
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 16),

          // 🔹 Description
          Text(
            t.landingDescription, // ✅ localized
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // 🔹 Bullet Points
          _BulletPoint(
            text: t.bulletOfferSongs, // ✅ localized
            color: Colors.blue,
          ),
          _BulletPoint(
            text: t.bulletFindPlaylists, // ✅ localized
            color: Colors.green,
          ),
          _BulletPoint(
            text: t.bulletFindInfluencers, // ✅ localized
            color: Colors.pink,
          ),

          const SizedBox(height: 32),

          // 🔹 CTA Button
          SizedBox(
            width: double.infinity,
            child: HoverWidth(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () {
                  context.go('/login');
                },
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFC3228E), Color(0xFFBB1B50)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    alignment: Alignment.center,
                    child: Text(
                      t.ctaStartNow, // ✅ localized
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Footer link
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                context.go('/register');
              },
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                  children: [
                    TextSpan(text: "${t.footerNewHere} "), // ✅ localized
                    TextSpan(
                      text: t.footerCreateAccount, // ✅ localized
                      style: TextStyle(
                        color: Colors.blue[300],
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final Color color;

  const _BulletPoint({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.8),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
