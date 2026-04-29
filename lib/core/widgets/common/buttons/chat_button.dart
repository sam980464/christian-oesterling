import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/l10_extension.dart';

class ChatButtonContainer extends StatelessWidget {
  final bool isOwner;
  final bool alreadyPaid;

  final VoidCallback onOwnerTap;
  final VoidCallback onChatTap;

  const ChatButtonContainer({
    super.key,
    required this.isOwner,
    required this.alreadyPaid,
    required this.onOwnerTap,
    required this.onChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: _buildButton(context),
    );
  }

  Widget _buildButton(BuildContext context) {
    // 🔹 CASE 1: Playlist owner
    if (isOwner) {
      return ElevatedButton.icon(
        onPressed: onOwnerTap,
        icon: const Icon(Icons.inbox, size: 18),
        label: FittedBox(child: Text(context.l10n.chatOwnerButton)),
        style: _style(Colors.green.shade600),
      );
    }

    // 🔹 CASE 2: Already paid
    if (alreadyPaid) {
      return ElevatedButton.icon(
        onPressed: onChatTap,
        icon: const Icon(Icons.chat, size: 18),
        label: FittedBox(child: Text(context.l10n.chatAlreadyUnlocked)),
        style: _style(const Color.fromARGB(255, 224, 124, 9)),
      );
    }

    // 🔹 CASE 3: Pay & chat
    return ElevatedButton.icon(
      onPressed: onChatTap,
      icon: const Icon(Icons.message, size: 18),
      label: FittedBox(child: Text(context.l10n.chatContactButton)),
      style: _style(const Color(0xFF2563EB)),
    );
  }

  ButtonStyle _style(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      elevation: 0,
      textStyle: const TextStyle(
        fontFamily: "Nunito",
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
