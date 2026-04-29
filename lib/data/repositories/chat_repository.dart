import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/constants/app_collections.dart';
import '../../domain/repositories/i_chat_repository.dart';

class ChatRepository implements IChatRepository {
  ChatRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<void> resetUnread(String chatId, String currentUser) async {
    final chatRef = _firestore.collection(AppCollections.chats).doc(chatId);

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(chatRef);
      if (!snap.exists) return;

      final unread = Map<String, dynamic>.from(
        snap.data()?['unreadCount'] ?? {},
      );
      unread[currentUser] = 0;

      tx.set(chatRef, {'unreadCount': unread}, SetOptions(merge: true));
    });
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatId) {
    return _firestore
        .collection(AppCollections.chats)
        .doc(chatId)
        .collection(AppSubCollections.messages)
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  @override
  Future<void> sendMessage({
    required String chatId,
    required String currentUser,
    required String message,
  }) async {
    final chatRef = _firestore.collection(AppCollections.chats).doc(chatId);
    final messageRef = chatRef.collection(AppSubCollections.messages).doc();

    await _firestore.runTransaction((tx) async {
      final chatSnap = await tx.get(chatRef);
      if (!chatSnap.exists) return;

      final chatData = chatSnap.data() as Map<String, dynamic>;
      final participants = List<String>.from(chatData['participants'] ?? []);
      if (participants.isEmpty) return;

      final receiver = participants.firstWhere((p) => p != currentUser);
      final unreadMap = Map<String, dynamic>.from(chatData['unreadCount'] ?? {});
      final receiverUnread = unreadMap[receiver] ?? 0;

      tx.set(messageRef, {
        'sender': currentUser,
        'text': message,
        'createdAt': FieldValue.serverTimestamp(),
        'readBy': [currentUser],
      });

      tx.update(chatRef, {
        'lastMessage': message,
        'lastMessageSender': currentUser,
        'updatedAt': FieldValue.serverTimestamp(),
        'unreadCount.$receiver': receiverUnread + 1,
        'unreadCount.$currentUser': 0,
      });
    });
  }

  @override
  Stream<int> streamTotalUnread(String username) {
    return Rx.combineLatest2<int, int, int>(
      streamPlaylistUnread(username),
      streamInfluencerUnread(username),
      (a, b) => a + b,
    );
  }

  @override
  Stream<int> streamPlaylistUnread(String username) {
    return _firestore
        .collection(AppCollections.chats)
        .where('participants', arrayContains: username)
        .snapshots()
        .map((snapshot) => snapshot.docs.fold<int>(0, (total, doc) {
              final unread = Map<String, dynamic>.from(
                doc.data()['unreadCount'] ?? {},
              );
              return total + ((unread[username] ?? 0) as int);
            }));
  }

  @override
  Stream<int> streamInfluencerUnread(String username) {
    return _firestore
        .collection(AppCollections.influencerChats)
        .where('participants', arrayContains: username)
        .snapshots()
        .map((snapshot) => snapshot.docs.fold<int>(0, (total, doc) {
              final unread = Map<String, dynamic>.from(
                doc.data()['unreadCount'] ?? {},
              );
              return total + ((unread[username] ?? 0) as int);
            }));
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamPlaylistChats(
    String username,
  ) {
    return _firestore
        .collection(AppCollections.chats)
        .where('participants', arrayContains: username)
        .snapshots();
  }
}
