import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../domain/repositories/i_music_repository.dart';

// One-time fetch providers
final streamingPlatformsProvider = FutureProvider<List<String>>(
  (ref) => sl<IMusicRepository>().getStreamingPlatforms(),
);

final genresProvider = FutureProvider<List<String>>(
  (ref) => sl<IMusicRepository>().getGenres(),
);

final socialPlatformsProvider = FutureProvider<List<String>>(
  (ref) => sl<IMusicRepository>().getSocialPlatforms(),
);

class MusicState {
  const MusicState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });
  final bool isLoading;
  final String? error;
  final bool success;

  MusicState copyWith({bool? isLoading, String? error, bool? success}) =>
      MusicState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        success: success ?? this.success,
      );
}

class MusicViewModel extends Notifier<MusicState> {
  IMusicRepository get _repo => sl<IMusicRepository>();

  @override
  MusicState build() => const MusicState();

  Future<bool> submitSong(Map<String, dynamic> songData) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    try {
      await _repo.submitSong(songData);
      state = state.copyWith(isLoading: false, success: true);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  String? validateUrl(String? value, {bool isRequired = true}) =>
      _repo.validateUrl(value, isRequired: isRequired);

  bool validateAudioFile(List<int> bytes) =>
      _repo.validateAudioFile(Uint8List.fromList(bytes));

  List<String> getFilteredGenres({
    required List<String> allGenres,
    required List<String?> selectedGenres,
    String? currentValue,
  }) =>
      _repo.getFilteredGenres(
        allGenres: allGenres,
        selectedGenres: selectedGenres,
        currentValue: currentValue,
      );
}

final musicViewModelProvider = NotifierProvider<MusicViewModel, MusicState>(
  MusicViewModel.new,
);
