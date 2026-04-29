import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:music_swap/core/di/service_locator.dart';
import 'package:music_swap/domain/repositories/i_auth_repository.dart';
import 'package:music_swap/domain/repositories/i_chat_repository.dart';

class MusicSwipeFooter extends StatefulWidget {
  final int activeIndex;
  final VoidCallback? onHeart;
  final VoidCallback? onChat;
  final VoidCallback? onAdd;
  final VoidCallback? onTrophy;
  final VoidCallback? onVolume;

  const MusicSwipeFooter({
    super.key,
    this.onHeart,
    this.onChat,
    required this.activeIndex,
    this.onAdd,
    this.onTrophy,
    this.onVolume,
  });

  static const double footerHeight = 64;

  @override
  State<MusicSwipeFooter> createState() => _MusicSwipeFooterState();
}

class _MusicSwipeFooterState extends State<MusicSwipeFooter> {
  final IChatRepository _chatRepo = sl<IChatRepository>();

  String _username = '';

  @override
  void initState() {
    super.initState();
    _username =
        FirebaseAuth.instance.currentUser?.displayName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: BottomAppBar(
        elevation: 6,
        color: Colors.white,
        child: _footerContent(context),
      ),
    );
  }

  Widget _footerContent(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final bool compact = w < 360;

    return Row(
      children: [
        Expanded(
          child: Center(
            child: _iconButton(
              icon: Icons.favorite,
              color: Colors.pink,
              size: compact ? 22 : 26,
              isActive: widget.activeIndex == 0,
              compact: compact,
              onTap: () => context.go('/welcome'),
            ),
          ),
        ),

        // ── Chat button with unread badge ──────────────────────────────
        Expanded(
          child: Center(
            child: StreamBuilder<int>(
              stream: _username.isNotEmpty
                  ? _chatRepo.streamTotalUnread(_username)
                  : const Stream.empty(),
              builder: (context, snapshot) {
                final unread = snapshot.data ?? 0;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _iconButton(
                      icon: Icons.chat_bubble_outline,
                      color: Colors.black87,
                      size: compact ? 22 : 26,
                      isActive: widget.activeIndex == 1,
                      compact: compact,
                      onTap: () async {
                        final router = GoRouter.of(context);
                        if (_username.isEmpty) {
                          final username =
                              await sl<IAuthRepository>().getUsername();
                          if (!mounted) return;
                          if (username.isEmpty) return;
                          setState(() => _username = username);
                        }
                        router.go('/chat-inbox');
                      },
                    ),
                    if (unread > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: _badge(unread),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        // ──────────────────────────────────────────────────────────────

        Expanded(
          child: Center(
            child: _iconButton(
              icon: Icons.add,
              color: Colors.black,
              size: compact ? 22 : 26,
              compact: compact,
              isActive: widget.activeIndex == 2,
              onTap: () => context.go('/add-content'),
            ),
          ),
        ),

        Expanded(
          child: Center(
            child: _iconButton(
              icon: Icons.emoji_events,
              color: Colors.black87,
              compact: compact,
              size: compact ? 22 : 26,
              isActive: widget.activeIndex == 3,
              onTap: widget.onTrophy,
            ),
          ),
        ),

        Expanded(
          child: Center(
            child: _iconButton(
              icon: Icons.volume_up,
              color: Colors.black87,
              compact: compact,
              size: compact ? 22 : 26,
              isActive: widget.activeIndex == 4,
              onTap: widget.onVolume,
            ),
          ),
        ),
      ],
    );
  }

  Widget _badge(int count) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      child: Text(
        count > 99 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required Color color,
    required double size,
    required bool compact,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    final double circleSize = size * (compact ? 1.8 : 2.0);
    final double iconSize = size * 0.9;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(circleSize / 2),
      splashColor: color.withValues(alpha: 0.2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: circleSize,
        height: circleSize,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? color : Colors.white,
          border: Border.all(
            color: isActive
                ? color.withValues(alpha: 0.3)
                : Colors.grey.shade300,
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: isActive ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
