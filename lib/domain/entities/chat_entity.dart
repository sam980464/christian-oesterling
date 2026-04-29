import 'package:cloud_firestore/cloud_firestore.dart';

class ChatEntity {
  const ChatEntity({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.unreadCount,
    this.lastMessageSender,
    this.updatedAt,
    this.influencerId,
    this.ownerUsername,
  });

  final String id;
  final List<String> participants;
  final String lastMessage;
  final Map<String, int> unreadCount;
  final String? lastMessageSender;
  final Timestamp? updatedAt;
  final String? influencerId;
  final String? ownerUsername;
}
