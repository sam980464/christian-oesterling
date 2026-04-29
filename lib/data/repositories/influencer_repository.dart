import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_collections.dart';
import '../../domain/entities/influencer_chat_state.dart';
import '../../domain/repositories/i_influencer_repository.dart';

class InfluencerRepository implements IInfluencerRepository {
  InfluencerRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  @override
  Future<String?> uploadInfluencerImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final ref = _storage.ref('influencer_images/$fileName');
      final snapshot = await ref.putData(
        bytes,
        SettableMetadata(cacheControl: 'no-store', contentType: 'image/jpeg'),
      );
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Image upload failed: $e');
      return null;
    }
  }

  @override
  Future<void> createInfluencer({
    required String title,
    required String platform,
    required List<String> genres,
    required int followers,
    required String createdBy,
    String? biography,
    String? imageUrl,
  }) async {
    await _firestore.collection(AppCollections.influencers).add({
      'title': title,
      'platform': platform,
      'genre': genres,
      'followers': followers,
      'imageUrl': imageUrl,
      'createdBy': createdBy,
      'biography': biography,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<List<QueryDocumentSnapshot>> streamInfluencers() {
    return _firestore
        .collection(AppCollections.influencers)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  @override
  Future<int> getTotalInfluencersCount() async {
    try {
      final snapshot = await _firestore
          .collection(AppCollections.influencers)
          .where('isActive', isEqualTo: true)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      debugPrint('Failed to get influencers count: $e');
      return 0;
    }
  }

  @override
  Future<bool> markInfluencerAsSeen({
    required String influencerId,
    required String username,
  }) async {
    final ref = _firestore
        .collection(AppCollections.influencers)
        .doc(influencerId);

    return _firestore.runTransaction<bool>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data() ?? {};
      final List<dynamic> seenUsers = data['seenUsers'] ?? [];

      if (seenUsers.contains(username)) return false;

      transaction.update(ref, {
        'seenUsers': FieldValue.arrayUnion([username]),
      });
      return true;
    });
  }

  @override
  Future<InfluencerChatState> getChatState({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
  }) async {
    if (currentUsername == influencerOwner) {
      return InfluencerChatState.ownerInbox;
    }

    final userDoc = await _firestore
        .collection(AppCollections.users)
        .doc(currentUid)
        .get();

    final List<dynamic> paid = userDoc.data()?['paidInfluencers'] ?? [];
    if (paid.contains(influencerId)) {
      return InfluencerChatState.alreadyPaid;
    }

    return InfluencerChatState.payToChat;
  }

  @override
  Future<String> startInfluencerChat({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
    required bool alreadyPaid,
  }) async {
    final chatId = '${influencerId}_$currentUid';
    final chatRef = _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId);

    final chatSnap = await chatRef.get();
    if (!chatSnap.exists) {
      await chatRef.set({
        'influencerId': influencerId,
        'ownerUsername': influencerOwner,
        'participants': [currentUsername, influencerOwner],
        'lastMessage': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'unreadCount': {
          currentUsername: 0,
          influencerOwner: 0,
        },
      });
    }

    return chatId;
  }

  @override
  Future<void> sendInfluencerMessage({
    required String chatId,
    required String sender,
    required String message,
  }) async {
    final chatRef = _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId);

    await _firestore.runTransaction((tx) async {
      final chatSnap = await tx.get(chatRef);
      final chatData = chatSnap.data() ?? {};
      final participants = List<String>.from(chatData['participants'] ?? []);
      final unread = Map<String, dynamic>.from(chatData['unreadCount'] ?? {});

      for (final user in participants) {
        if (user != sender) {
          unread[user] = (unread[user] ?? 0) + 1;
        }
      }

      tx.set(
        chatRef.collection(AppSubCollections.messages).doc(),
        {
          'sender': sender,
          'text': message,
          'createdAt': FieldValue.serverTimestamp(),
          'readBy': [sender],
        },
      );

      tx.update(chatRef, {
        'lastMessage': message,
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessageSender': sender,
        'unreadCount': unread,
      });
    });
  }

  @override
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> streamInfluencerInbox(
    String currentUsername,
  ) {
    return _firestore
        .collection(AppCollections.influencerChats)
        .where('participants', arrayContains: currentUsername)
        .snapshots()
        .map((snapshot) {
      final docs = snapshot.docs.toList();
      docs.sort((a, b) {
        final aTime = a.data()['updatedAt'] as Timestamp?;
        final bTime = b.data()['updatedAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });
      return docs;
    });
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamInfluencerMessages(
    String chatId,
  ) {
    return _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId)
        .collection(AppSubCollections.messages)
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamInfluencerChat(
    String chatId,
  ) {
    return _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId)
        .snapshots();
  }

  @override
  Future<void> markMessagesAsRead({
    required String chatId,
    required String username,
  }) async {
    final messagesRef = _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId)
        .collection(AppSubCollections.messages);

    final unread = await messagesRef
        .where('readBy', whereNotIn: [username]).get();

    for (final doc in unread.docs) {
      await doc.reference.update({
        'readBy': FieldValue.arrayUnion([username]),
      });
    }
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamOwnerInbox(
    String ownerUsername,
  ) {
    return _firestore
        .collection(AppCollections.influencerChats)
        .where('ownerUsername', isEqualTo: ownerUsername)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  @override
  Future<String> openOrCreateInfluencerChat({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
  }) async {
    final state = await getChatState(
      influencerId: influencerId,
      influencerOwner: influencerOwner,
      currentUsername: currentUsername,
      currentUid: currentUid,
    );

    return startInfluencerChat(
      influencerId: influencerId,
      influencerOwner: influencerOwner,
      currentUsername: currentUsername,
      currentUid: currentUid,
      alreadyPaid: state == InfluencerChatState.alreadyPaid,
    );
  }

  @override
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fetchMyInfluencers({
    required String username,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(AppCollections.influencers)
          .where('createdBy', isEqualTo: username.trim())
          .get();
      return snapshot.docs;
    } catch (e) {
      debugPrint('Failed to fetch user influencers: $e');
      return [];
    }
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamActiveInfluencers() {
    return _firestore
        .collection(AppCollections.influencers)
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyActiveInfluencers(
    String username,
  ) {
    return _firestore
        .collection(AppCollections.influencers)
        .where('createdBy', isEqualTo: username)
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  @override
  Future<void> deleteInfluencer(String id) async {
    await _firestore
        .collection(AppCollections.influencers)
        .doc(id)
        .delete();
  }

  @override
  Future<void> updateInfluencer(String id, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppCollections.influencers)
        .doc(id)
        .update(data);
  }

  @override
  Future<void> resetInfluencerChatUnread({
    required String chatId,
    required String username,
  }) async {
    await _firestore
        .collection(AppCollections.influencerChats)
        .doc(chatId)
        .update({'unreadCount.$username': 0});
  }
}
