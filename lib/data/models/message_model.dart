import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.sender,
    required super.text,
    required super.readBy,
    super.createdAt,
  });

  factory MessageModel.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return MessageModel(
      id: doc.id,
      sender: data['sender'] ?? '',
      text: data['text'] ?? '',
      readBy: List<String>.from(data['readBy'] ?? []),
      createdAt: data['createdAt'] as Timestamp?,
    );
  }
}
