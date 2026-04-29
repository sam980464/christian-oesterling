import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class IPlaylistRepository {
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> streamMyPlaylists(
    String username,
  );

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fetchMyPlaylists(
    String username,
  );

  /// Streams active playlists created by [username].
  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyActivePlaylists(
    String username,
  );

  /// Streams all active playlists with optional filters.
  Stream<QuerySnapshot<Map<String, dynamic>>> streamActivePlaylists({
    String? genre,
    String? platform,
    bool? exchange,
  });

  /// Streams all playlist chats where [username] is a participant.
  Stream<QuerySnapshot<Map<String, dynamic>>> streamChatsForUser(
    String username,
  );

  /// Streams chats for a specific playlist where [username] is a participant.
  Stream<QuerySnapshot<Map<String, dynamic>>> streamChatsForPlaylist({
    required String playlistId,
    required String username,
  });

  /// Creates a new playlist document with [data].
  Future<void> createPlaylist(Map<String, dynamic> data);

  /// Uploads a playlist image and returns its download URL.
  Future<String?> uploadPlaylistImage({
    required Uint8List bytes,
    required String fileName,
  });

  /// Updates playlist document [id] with [data].
  Future<void> updatePlaylist(String id, Map<String, dynamic> data);

  /// Deletes playlist document [id].
  Future<void> deletePlaylist(String id);

  /// Marks a playlist as seen by [username].
  Future<void> markPlaylistAsSeen({
    required String playlistId,
    required String username,
  });

  /// Unlocks a playlist chat for the user (adds playlistId to paidChats).
  Future<void> unlockPlaylistChat({
    required String userId,
    required String playlistId,
  });

  /// Opens an existing playlist chat or creates a new one.
  /// Returns the chat document ID.
  Future<String> openOrCreatePlaylistChat({
    required String playlistId,
    required String playlistOwner,
    required String currentUsername,
  });
}
