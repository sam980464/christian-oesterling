import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_collections.dart';
import '../../domain/repositories/i_playlist_repository.dart';

class PlaylistRepository implements IPlaylistRepository {
  PlaylistRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  @override
  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> streamMyPlaylists(
    String username,
  ) {
    return _firestore
        .collection(AppCollections.playlists)
        .where('createdBy', isEqualTo: username.trim())
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  @override
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> fetchMyPlaylists(
    String username,
  ) async {
    final snapshot = await _firestore
        .collection(AppCollections.playlists)
        .where('createdBy', isEqualTo: username.trim())
        .get();
    return snapshot.docs;
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyActivePlaylists(
    String username,
  ) {
    return _firestore
        .collection(AppCollections.playlists)
        .where('createdBy', isEqualTo: username)
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamActivePlaylists({
    String? genre,
    String? platform,
    bool? exchange,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection(AppCollections.playlists)
        .where('isActive', isEqualTo: true);

    if (genre != null) {
      query = query.where('genres', arrayContains: genre);
    }
    if (platform != null) {
      query = query.where('platform', isEqualTo: platform);
    }
    if (exchange != null) {
      query = query.where('songExchange', isEqualTo: exchange);
    }
    return query.snapshots();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamChatsForUser(
    String username,
  ) {
    return _firestore
        .collection(AppCollections.chats)
        .where('participants', arrayContains: username)
        .snapshots();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> streamChatsForPlaylist({
    required String playlistId,
    required String username,
  }) {
    return _firestore
        .collection(AppCollections.chats)
        .where('playlistId', isEqualTo: playlistId)
        .where('participants', arrayContains: username)
        .snapshots();
  }

  @override
  Future<void> createPlaylist(Map<String, dynamic> data) async {
    await _firestore.collection(AppCollections.playlists).add(data);
  }

  @override
  Future<String?> uploadPlaylistImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final ref = _storage.ref('playlist_images/$fileName');
      final snapshot = await ref.putData(
        bytes,
        SettableMetadata(cacheControl: 'no-store', contentType: 'image/jpeg'),
      );
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Playlist image upload failed: $e');
      return null;
    }
  }

  @override
  Future<void> updatePlaylist(String id, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppCollections.playlists)
        .doc(id)
        .update(data);
  }

  @override
  Future<void> deletePlaylist(String id) async {
    await _firestore
        .collection(AppCollections.playlists)
        .doc(id)
        .delete();
  }

  @override
  Future<void> markPlaylistAsSeen({
    required String playlistId,
    required String username,
  }) async {
    try {
      await _firestore
          .collection(AppCollections.playlists)
          .doc(playlistId)
          .update({
        'seenUsers': FieldValue.arrayUnion([username]),
      });
    } catch (_) {}
  }

  @override
  Future<void> unlockPlaylistChat({
    required String userId,
    required String playlistId,
  }) async {
    await _firestore
        .collection(AppCollections.users)
        .doc(userId)
        .update({
      'paidChats': FieldValue.arrayUnion([playlistId]),
    });
  }

  @override
  Future<String> openOrCreatePlaylistChat({
    required String playlistId,
    required String playlistOwner,
    required String currentUsername,
  }) async {
    final existing = await _firestore
        .collection(AppCollections.chats)
        .where('playlistId', isEqualTo: playlistId)
        .where('participants', arrayContains: currentUsername)
        .get();

    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }

    final newChat = await _firestore.collection(AppCollections.chats).add({
      'participants': [currentUsername, playlistOwner],
      'playlistId': playlistId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageSender': '',
      'unreadCount': {currentUsername: 0, playlistOwner: 0},
    });
    return newChat.id;
  }
}
