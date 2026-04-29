import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_entity.dart';

class ChatModel extends ChatEntity {
  const ChatModel({
    required super.id,
    required super.participants,
    required super.lastMessage,
    required super.unreadCount,
    super.lastMessageSender,
    super.updatedAt,
    super.influencerId,
    super.ownerUsername,
  });

  factory ChatModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final rawUnread = Map<String, dynamic>.from(data['unreadCount'] ?? {});
    return ChatModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      unreadCount: rawUnread.map((k, v) => MapEntry(k, (v as num).toInt())),
      lastMessageSender: data['lastMessageSender'],
      updatedAt: data['updatedAt'] as Timestamp?,
      influencerId: data['influencerId'],
      ownerUsername: data['ownerUsername'],
    );
  }
}
