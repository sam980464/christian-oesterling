import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../domain/repositories/i_playlist_repository.dart';

// Stream of current user's playlists
final myPlaylistsProvider = StreamProvider.family<
    List<QueryDocumentSnapshot<Map<String, dynamic>>>, String>(
  (ref, username) =>
      sl<IPlaylistRepository>().streamMyPlaylists(username),
);

class PlaylistState {
  const PlaylistState({
    this.isLoading = false,
    this.error,
    this.playlists = const [],
  });
  final bool isLoading;
  final String? error;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> playlists;

  PlaylistState copyWith({
    bool? isLoading,
    String? error,
    List<QueryDocumentSnapshot<Map<String, dynamic>>>? playlists,
  }) =>
      PlaylistState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        playlists: playlists ?? this.playlists,
      );
}

class PlaylistViewModel extends Notifier<PlaylistState> {
  IPlaylistRepository get _repo => sl<IPlaylistRepository>();

  @override
  PlaylistState build() => const PlaylistState();

  Future<void> loadPlaylists(String username) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final playlists = await _repo.fetchMyPlaylists(username);
      state = state.copyWith(isLoading: false, playlists: playlists);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final playlistViewModelProvider =
    NotifierProvider<PlaylistViewModel, PlaylistState>(
  PlaylistViewModel.new,
);
