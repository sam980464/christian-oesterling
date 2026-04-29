import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../entities/influencer_chat_state.dart';

abstract interface class IInfluencerRepository {
  Future<String?> uploadInfluencerImage({
    required Uint8List bytes,
    required String fileName,
  });

  Future<void> createInfluencer({
    required String title,
    required String platform,
    required List<String> genres,
    required int followers,
    required String createdBy,
    String? biography,
    String? imageUrl,
  });

  Stream<List<QueryDocumentSnapshot>> streamInfluencers();

  Future<int> getTotalInfluencersCount();

  Future<bool> markInfluencerAsSeen({
    required String influencerId,
    required String username,
  });

  Future<InfluencerChatState> getChatState({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
  });

  Future<String> startInfluencerChat({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
    required bool alreadyPaid,
  });

  Future<void> sendInfluencerMessage({
    required String chatId,
    required String sender,
    required String message,
  });

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> streamInfluencerInbox(
    String currentUsername,
  );

  Stream<QuerySnapshot<Map<String, dynamic>>> streamInfluencerMessages(
    String chatId,
  );

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamInfluencerChat(
    String chatId,
  );

  Future<void> markMessagesAsRead({
    required String chatId,
    required String username,
  });

  Stream<QuerySnapshot<Map<String, dynamic>>> streamOwnerInbox(
    String ownerUsername,
  );

  Future<String> openOrCreateInfluencerChat({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
  });

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fetchMyInfluencers({
    required String username,
  });

  /// Streams all active influencers (for swipe page).
  Stream<QuerySnapshot<Map<String, dynamic>>> streamActiveInfluencers();

  /// Streams active influencers created by [username].
  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyActiveInfluencers(
    String username,
  );

  /// Deletes the influencer document by [id].
  Future<void> deleteInfluencer(String id);

  /// Updates the influencer document [id] with [data].
  Future<void> updateInfluencer(String id, Map<String, dynamic> data);

  /// Resets the unread count for [username] in an influencer chat.
  Future<void> resetInfluencerChatUnread({
    required String chatId,
    required String username,
  });
}
