import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/common/ad_banner_widget.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../domain/repositories/i_chat_repository.dart';
import '../../../services/in_app_chat_notification_service.dart';
import '../../../widgets/app_footer_widget.dart';

class PlaylistChatPage extends StatefulWidget {
  final String chatId;
  final String currentUser;
  final String playlistOwner;
  final String playlistId;

  const PlaylistChatPage({
    super.key,
    required this.chatId,
    required this.currentUser,
    required this.playlistOwner,
    required this.playlistId,
  });

  @override
  State<PlaylistChatPage> createState() => _PlaylistChatPageState();
}

class _PlaylistChatPageState extends State<PlaylistChatPage> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    InAppChatNotificationService.activeChatId = widget.chatId;
    _resetUnread();
  }

  @override
  void dispose() {
    InAppChatNotificationService.activeChatId = null;
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _resetUnread() async {
    try {
      await sl<IChatRepository>().resetUnread(widget.chatId, widget.currentUser);
    } catch (e) {
      debugPrint('Reset unread error: $e');
    }
  }

  Future<void> _sendMessage() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) return;
    await sl<IChatRepository>().sendMessage(
      chatId: widget.chatId,
      currentUser: widget.currentUser,
      message: msg,
    );
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.playlistOwner,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: ClipRRect(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white, Colors.white],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.chatBackground,
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.white.withValues(alpha: 0.12),
              child: Column(
                children: [Expanded(child: _messages()), _inputBar()],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 1),
    );
  }

  Widget _messages() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: sl<IChatRepository>().getMessages(widget.chatId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final messages = snapshot.data!.docs;

        if (messages.isEmpty) {
          return const Center(
            child: Text(
              'No messages yet 👋',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        // Build items list: insert an ad marker after every 3 consecutive
        // messages from the same sender.
        final items = <dynamic>[];
        String? lastSender;
        int consecutiveCount = 0;
        for (final doc in messages) {
          final sender = doc.data()['sender'] as String?;
          if (sender == lastSender) {
            consecutiveCount++;
          } else {
            lastSender = sender;
            consecutiveCount = 1;
          }
          items.add(doc);
          if (consecutiveCount == 3) {
            items.add('ad');
            lastSender = null;
            consecutiveCount = 0;
          }
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: items.length,
          itemBuilder: (context, index) {
            if (items[index] == 'ad') {
              return AdBannerWidget(
                text: context.l10n.advertisement,
                style: AdBannerStyle.image,
                location: AdLocation.chat,
                imageHeight: 60,
              );
            }
            final msg = (items[index] as QueryDocumentSnapshot<Map<String, dynamic>>).data();
            final isMe = msg['sender'] == widget.currentUser;

            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                constraints: BoxConstraints(maxWidth: context.bubbleMaxWidth),
                decoration: BoxDecoration(
                  color: isMe ? const Color(0xFF2563EB) : Colors.grey.shade300,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(12),
                    topRight: const Radius.circular(12),
                    bottomLeft:
                        isMe ? const Radius.circular(12) : Radius.zero,
                    bottomRight:
                        isMe ? Radius.zero : const Radius.circular(12),
                  ),
                ),
                child: Text(
                  msg['text'] ?? '',
                  style: TextStyle(
                    color: isMe ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _inputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Nachricht schreiben...',
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: Color(0xFF2563EB)),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
