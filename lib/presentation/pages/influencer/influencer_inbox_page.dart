import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/di/service_locator.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import './influencer_chat_page.dart';
import '../../../widgets/app_footer_widget.dart';

class InfluencerInboxPage extends StatelessWidget {
  final String currentUsername;

  const InfluencerInboxPage({super.key, required this.currentUsername});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF9C27B0),
                Color(0xFF2196F3),
                Color(0xFF00BCD4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        title: const Text(
          'Influencer Chats',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF9C27B0),
                  Color(0xFF2196F3),
                  Color(0xFF00BCD4),
                ],
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: StreamBuilder<
              List<QueryDocumentSnapshot<Map<String, dynamic>>>
            >(
              stream: sl<IInfluencerRepository>().streamInfluencerInbox(
                currentUsername,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _emptyState();
                }

                final chats = snapshot.data!;

                return ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final chatDoc = chats[index];
                    final chat = chatDoc.data();

                    final participants = List<String>.from(
                      chat['participants'] ?? [],
                    );
                    final otherUser = participants.firstWhere(
                      (u) => u != currentUsername,
                      orElse: () => 'Unknown',
                    );
                    final isUnread =
                        chat['lastMessageSender'] != currentUsername;

                    return Card(
                      color: Colors.white.withValues(alpha: 0.15),
                      child: ListTile(
                        title: Text(
                          otherUser,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: isUnread
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          chat['lastMessage'] ?? 'No messages yet',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: isUnread
                            ? const Icon(
                                Icons.circle,
                                color: Colors.green,
                                size: 10,
                              )
                            : null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => InfluencerChatPage(
                              chatId: chatDoc.id,
                              currentUsername: currentUsername,
                              influencerOwner: otherUser,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 1),
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Text(
        'No influencer chats yet 👋\nStart a conversation!',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white70),
      ),
    );
  }
}
