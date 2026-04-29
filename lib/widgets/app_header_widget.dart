

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';
// import 'package:music_swap/pages/coins_page.dart'; // COINS HIDDEN
import 'package:music_swap/core/widgets/common/ad_banner_widget.dart';
import 'package:music_swap/domain/entities/ad_entity.dart';
import 'package:music_swap/presentation/pages/profile/my_profile_page.dart';

class AppHeader extends StatelessWidget {
  final String version;
  final bool showAd;

  const AppHeader({super.key, required this.version, this.showAd = false});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 🔹 If no Firebase user is logged in, hide the header
    if (user == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // 🔹 Show progress indicator while Firestore loads
          return const LinearProgressIndicator(minHeight: 2);
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          // 🔹 Fallback header while Firestore syncs the document
          return _buildHeader(context, user.displayName ?? "Loading...", 0, showAd);
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        final username = data['username']?.toString().trim() ?? "";
        // final coins = (data['coins'] ?? 0).toDouble(); // COINS HIDDEN

        // 🔹 If username temporarily missing, fallback to displayName
        return _buildHeader(
          context,
          username.isEmpty ? (user.displayName ?? "User") : username,
          0, // COINS HIDDEN
          showAd,
        );
      },
    );
  }


void _showFeedbackBottomSheet(BuildContext context) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => _FeedbackDialog(user: user),
  );
}

  Widget _buildHeader(BuildContext context, String username, double coins, bool showAd) {
    final w = MediaQuery.of(context).size.width;
    final bool ultraNarrow = w < 200;
    final bool isMobile = w < 460;
    final double fontSize = isMobile ? 10 : 13;
    final double pillH = isMobile ? 6 : 12;
    final double pillV = isMobile ? 4 : 6;

    final leftRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildVersion(context, fontSize, pillH, pillV),
        const SizedBox(width: 6),
        _buildFeedbackButton(context, fontSize, pillH, pillV),
      ],
    );

    final rightRow = Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildUser(username, fontSize, pillH, pillV, isMobile, context),
        // _buildCoins(context, coins, fontSize, pillH, pillV), // COINS HIDDEN
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 16,
            vertical: isMobile ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ultraNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        leftRow,
                        // _buildCoins(context, coins, fontSize, pillH, pillV), // COINS HIDDEN
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildUser(
                        username, fontSize, pillH, pillV, isMobile, context),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [leftRow, rightRow],
                ),
        ),
        // Ad placeholder — top of every page
        if (showAd)
          AdBannerWidget(
            text: context.l10n.advertisement,
            style: AdBannerStyle.image,
            location: AdLocation.all,
            imageHeight: 72,
          ),
      ],
    );
  }

  Widget _buildVersion(BuildContext context, double fontSize, double h, double v) => GestureDetector(
    onTap: () => _showVersionDialog(context),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: h, vertical: v),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "V1.0",
        style: TextStyle(color: Colors.white, fontSize: fontSize),
      ),
    ),
  );

  void _showVersionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const _VersionDialog(),
    );
  }

  // Widget _buildFeedbackButton(double fontSize, double h, double v) =>
  //     ElevatedButton(
  //       style: ElevatedButton.styleFrom(
  //         backgroundColor: Colors.blue,
  //         foregroundColor: Colors.white,
  //         padding: EdgeInsets.symmetric(horizontal: h, vertical: v),
  //         textStyle: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
  //         minimumSize: Size.zero,
  //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(20),
  //         ),
  //       ),
  //       onPressed: onFeedback,
  //       child: const Text("Feedback"),
  //     );


Widget _buildFeedbackButton(
  BuildContext context,
  double fontSize,
  double h,
  double v,
) =>
GestureDetector(
    onTap: () => _showFeedbackBottomSheet(context),
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: h, vertical: v),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 51, 110, 237),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Feedback",
        style: TextStyle(color: Colors.white, fontSize: fontSize),
      ),
    ),
  );

  Widget _buildUser(
    String username,
    double fontSize,
    double h,
    double v,
    bool isMobile,
    BuildContext context,
  ) => GestureDetector(
    onTap: () => _showProfileBottomSheet(context),
    child: Container(
      constraints: BoxConstraints(maxWidth: isMobile ? 140 : 260),
      padding: EdgeInsets.symmetric(horizontal: h, vertical: v),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                fontSize: fontSize,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.settings, size: fontSize + 2, color: Colors.grey),
        ],
      ),
    ),
  );

  // COINS HIDDEN — _buildCoins and _showCoinsBottomSheet commented out
  // Widget _buildCoins(...) { ... }
  // void _showCoinsBottomSheet(...) { ... }

  void _showProfileBottomSheet(BuildContext context) => showGeneralDialog(

    context: context,
    barrierLabel: "Profile",
    barrierDismissible: true,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: 0.6,
          widthFactor: 1,
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.6,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: MyProfilePage(),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) => SlideTransition(
      position: Tween(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(anim),
      child: child,
    ),
  );
}

// ─── Version Dialog ───────────────────────────────────────────────────────────

class _VersionDialog extends StatelessWidget {
  const _VersionDialog();

  static const _features = [
    (Icons.people_outline, 'Foren ins Premium integrieren',
        'Community-Diskussionen und Musikforen für Premium-Nutzer'),
    (Icons.star_outline, 'Neues Label "Anmelden"',
        'Verbesserte Benutzerregistrierung und Anmeldeprozess'),
    (Icons.music_note_outlined, 'Songprobe abspielen',
        'Hörproben direkt in der App abspielen'),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.2,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.18),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
            // ── Header ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Version 1.0 – Was kommt als nächstes?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white12,
                      shape: const CircleBorder(),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // ── Current version card ──────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 18, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'Aktuelle Version: 1.0',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Alle Features sind aktiv und funktionsfähig',
                          style: TextStyle(
                              color: Colors.white60, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Coming soon header ────────────────────────
                  Row(
                    children: const [
                      Icon(Icons.star_outline,
                          color: Color(0xFFD4AF37), size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Coming Soon in Version 1.1',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Feature items ─────────────────────────────
                  for (final (icon, title, subtitle) in _features) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, color: Colors.white70, size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    )),
                                const SizedBox(height: 2),
                                Text(subtitle,
                                    style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A3000),
                              border: Border.all(
                                  color: const Color(0xFFD4AF37), width: 1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Coming Soon',
                              style: TextStyle(
                                color: Color(0xFFD4AF37),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 4),

                  // ── Footer ────────────────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      '🚀 Bleib dran für weitere Updates und neue Features!',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),       // Column
      ),         // SingleChildScrollView
      ),         // Container
    ),           // BackdropFilter
  ),             // ClipRRect
);               // Dialog
  }
}

// ─── Feedback Dialog ──────────────────────────────────────────────────────────

class _FeedbackDialog extends StatefulWidget {
  final User user;
  const _FeedbackDialog({required this.user});

  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog> {
  final _controller = TextEditingController();
  int _rating = 5;
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final msg = _controller.text.trim();
    if (msg.isEmpty) return;
    setState(() => _sending = true);
    await FirebaseFirestore.instance.collection('feedback').add({
      'message': msg,
      'rating': _rating,
      'userId': widget.user.uid,
      'email': widget.user.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.18),
                  Colors.white.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), width: 1.2),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Close button ────────────────────────────────
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white70),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white12,
                      shape: const CircleBorder(),
                    ),
                  ),
                ),

                // ── Message field ───────────────────────────────
                const Text('Deine Nachricht',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Teile uns deine Gedanken mit...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.6)),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Rating ──────────────────────────────────────
                const Text('Bewertung (1-10)',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(10, (i) {
                    final n = i + 1;
                    final selected = _rating == n;
                    return GestureDetector(
                      onTap: () => setState(() => _rating = n),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? const Color(0xFF2563EB)
                              : Colors.transparent,
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF2563EB)
                                : Colors.white38,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$n',
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 24),

                // ── Actions ─────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.4)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('Abbrechen',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _sending ? null : _send,
                        icon: _sending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white70))
                            : const Icon(Icons.send_outlined,
                                color: Colors.white70, size: 18),
                        label: const Text('Senden',
                            style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
