import 'package:flutter/material.dart';
import 'package:music_swap/domain/entities/influencer_chat_state.dart';

class CustomChatButton extends StatelessWidget {
  final InfluencerChatState state;
  final VoidCallback onChat;
  final VoidCallback onInbox;

  const CustomChatButton({
    super.key,
    required this.state,
    required this.onChat,
    required this.onInbox,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case InfluencerChatState.ownerInbox:
        return _button(
          text: "Empfangene Nachrichten",
          icon: Icons.inbox,
          color: Colors.green,
          onPressed: onInbox,
        );

      case InfluencerChatState.alreadyPaid:
        return _button(
          text: "Chat öffnen",
          icon: Icons.chat,
          color: Colors.orange,
          onPressed: onChat,
        );

      case InfluencerChatState.payToChat:
        return _button(
          text: "Kontaktieren für 10 Coins",
          icon: Icons.message,
          color: const Color(0xFF2563EB),
          onPressed: onChat,
        );
    }
  }

  Widget _button({
    required String text,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        elevation: 0,
      ),
    );
  }
}
