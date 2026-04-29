import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/di/service_locator.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import './influencer_chat_page.dart';

class InfluencerInboxTab extends StatelessWidget {
  final String currentUsername;

  const InfluencerInboxTab({super.key, required this.currentUsername});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      stream: sl<IInfluencerRepository>().streamInfluencerInbox(currentUsername),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text(
              'No influencer chats yet 👋',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        final chats = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chatDoc = chats[index];
            final chat = chatDoc.data();

            final participants = List<String>.from(chat['participants'] ?? []);
            final otherUser = participants.firstWhere(
              (u) => u != currentUsername,
              orElse: () => 'Unknown',
            );

            final unreadMap = Map<String, dynamic>.from(
              chat['unreadCount'] ?? {},
            );
            final int unreadCount = (unreadMap[currentUsername] ?? 0) as int;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: Colors.white.withValues(alpha: 0.15),
              child: ListTile(
                title: Text(
                  otherUser,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: unreadCount > 0
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  chat['lastMessage'] as String? ?? 'No messages yet',
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: unreadCount > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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
    );
  }
}
