import 'dart:io';
import 'dart:typed_data';

abstract interface class IMusicRepository {
  Future<List<String>> getStreamingPlatforms();

  Future<List<String>> getGenres();

  Future<List<String>> getSocialPlatforms();

  Future<void> submitSong(Map<String, dynamic> songData);

  Future<List<Map<String, dynamic>>> getPlaylistsByUser(String username);

  Future<String?> uploadFile(File file, String path);

  Future<String?> uploadBytes(Uint8List bytes, String path);

  bool validateAudioFile(Uint8List bytes);

  String? validateUrl(String? value, {bool isRequired = true});

  List<String> getFilteredGenres({
    required List<String> allGenres,
    required List<String?> selectedGenres,
    String? currentValue,
  });
}
