import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class IChatRepository {
  Future<void> resetUnread(String chatId, String currentUser);

  Stream<QuerySnapshot<Map<String, dynamic>>> getMessages(String chatId);

  Future<void> sendMessage({
    required String chatId,
    required String currentUser,
    required String message,
  });

  Stream<int> streamTotalUnread(String username);

  Stream<int> streamPlaylistUnread(String username);

  Stream<int> streamInfluencerUnread(String username);

  /// Streams all playlist chat documents for [username].
  Stream<QuerySnapshot<Map<String, dynamic>>> streamPlaylistChats(
    String username,
  );
}
