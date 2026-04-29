import 'package:cloud_firestore/cloud_firestore.dart';

class MessageEntity {
  const MessageEntity({
    required this.id,
    required this.sender,
    required this.text,
    required this.readBy,
    this.createdAt,
  });

  final String id;
  final String sender;
  final String text;
  final List<String> readBy;
  final Timestamp? createdAt;
}
