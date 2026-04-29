import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_collections.dart';
import '../../domain/repositories/i_music_repository.dart';

class MusicRepository implements IMusicRepository {
  MusicRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  @override
  Future<List<String>> getStreamingPlatforms() async {
    try {
      final snapshot =
          await _firestore.collection(AppCollections.streamingPlatforms).get();
      return snapshot.docs
          .map((doc) => doc['name'].toString().trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
    } catch (e) {
      debugPrint('Error fetching streaming platforms: $e');
      return [];
    }
  }

  @override
  Future<List<String>> getGenres() async {
    try {
      final snapshot =
          await _firestore.collection(AppCollections.genres).get();
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return data['name']?.toString();
          })
          .whereType<String>()
          .toList();
    } catch (e) {
      debugPrint('Error fetching genres: $e');
      return [];
    }
  }

  @override
  Future<List<String>> getSocialPlatforms() async {
    final snapshot =
        await _firestore.collection(AppCollections.socialPlatforms).get();
    return snapshot.docs
        .map((doc) => doc.data()['name']?.toString().trim())
        .whereType<String>()
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Future<void> submitSong(Map<String, dynamic> songData) async {
    await _firestore.collection(AppCollections.songs).add(songData);
  }

  @override
  Future<List<Map<String, dynamic>>> getPlaylistsByUser(String username) async {
    final query = await _firestore
        .collection(AppCollections.playlists)
        .where('createdBy', isEqualTo: username)
        .get();
    return query.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  @override
  Future<String?> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(
        file,
        SettableMetadata(cacheControl: 'no-store', contentType: 'image/jpeg'),
      );
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading file: $e');
      return null;
    }
  }

  @override
  Future<String?> uploadBytes(Uint8List bytes, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putData(
        bytes,
        SettableMetadata(cacheControl: 'no-store', contentType: 'image/jpeg'),
      );
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading bytes: $e');
      return null;
    }
  }

  @override
  bool validateAudioFile(Uint8List bytes) {
    if (bytes.isEmpty) { return false; }
    if (bytes.length >= 3 &&
        bytes[0] == 0x49 &&
        bytes[1] == 0x44 &&
        bytes[2] == 0x33) { return true; }
    if (bytes.length >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0) {
      return true;
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WAVE') { return true; }
    if (bytes.length >= 4 &&
        bytes[0] == 0x66 &&
        bytes[1] == 0x4C &&
        bytes[2] == 0x61 &&
        bytes[3] == 0x43) { return true; }
    if (bytes.length >= 4 &&
        bytes[0] == 0x4F &&
        bytes[1] == 0x67 &&
        bytes[2] == 0x67 &&
        bytes[3] == 0x53) { return true; }
    return false;
  }

  @override
  String? validateUrl(String? value, {bool isRequired = true}) {
    if (value == null || value.trim().isEmpty) {
      return isRequired ? 'Bitte gib einen Link ein' : null;
    }
    final regex = RegExp(r'^(http|https):\/\/[^\s$.?#].[^\s]*$');
    if (!regex.hasMatch(value.trim())) {
      return 'Bitte gib einen gültigen Link ein';
    }
    return null;
  }

  @override
  List<String> getFilteredGenres({
    required List<String> allGenres,
    required List<String?> selectedGenres,
    String? currentValue,
  }) {
    final selectedSet = selectedGenres.whereType<String>().toSet();
    return allGenres.where((genre) {
      if (genre == currentValue) return true;
      return !selectedSet.contains(genre);
    }).toList();
  }
}
