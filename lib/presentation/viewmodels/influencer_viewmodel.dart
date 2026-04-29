import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../domain/entities/influencer_chat_state.dart';
import '../../domain/repositories/i_influencer_repository.dart';

// All influencers stream
final influencersStreamProvider =
    StreamProvider<List<QueryDocumentSnapshot>>((ref) {
  return sl<IInfluencerRepository>().streamInfluencers();
});

// Influencer inbox stream
final influencerInboxProvider = StreamProvider.family<
    List<QueryDocumentSnapshot<Map<String, dynamic>>>, String>(
  (ref, username) =>
      sl<IInfluencerRepository>().streamInfluencerInbox(username),
);

// Owner inbox stream
final ownerInboxProvider =
    StreamProvider.family<QuerySnapshot<Map<String, dynamic>>, String>(
  (ref, ownerUsername) =>
      sl<IInfluencerRepository>().streamOwnerInbox(ownerUsername),
);

// Single chat stream
final influencerChatStreamProvider =
    StreamProvider.family<DocumentSnapshot<Map<String, dynamic>>, String>(
  (ref, chatId) =>
      sl<IInfluencerRepository>().streamInfluencerChat(chatId),
);

// Messages stream
final influencerMessagesProvider =
    StreamProvider.family<QuerySnapshot<Map<String, dynamic>>, String>(
  (ref, chatId) =>
      sl<IInfluencerRepository>().streamInfluencerMessages(chatId),
);

class InfluencerState {
  const InfluencerState({
    this.isLoading = false,
    this.error,
    this.myInfluencers = const [],
    this.activeChatId,
    this.chatState,
  });
  final bool isLoading;
  final String? error;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> myInfluencers;
  final String? activeChatId;
  final InfluencerChatState? chatState;

  InfluencerState copyWith({
    bool? isLoading,
    String? error,
    List<QueryDocumentSnapshot<Map<String, dynamic>>>? myInfluencers,
    String? activeChatId,
    InfluencerChatState? chatState,
  }) =>
      InfluencerState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        myInfluencers: myInfluencers ?? this.myInfluencers,
        activeChatId: activeChatId ?? this.activeChatId,
        chatState: chatState ?? this.chatState,
      );
}

class InfluencerViewModel extends Notifier<InfluencerState> {
  IInfluencerRepository get _repo => sl<IInfluencerRepository>();

  @override
  InfluencerState build() => const InfluencerState();

  Future<void> loadMyInfluencers(String username) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = await _repo.fetchMyInfluencers(username: username);
      state = state.copyWith(isLoading: false, myInfluencers: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createInfluencer({
    required String title,
    required String platform,
    required List<String> genres,
    required int followers,
    required String createdBy,
    String? biography,
    String? imageUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.createInfluencer(
        title: title,
        platform: platform,
        genres: genres,
        followers: followers,
        createdBy: createdBy,
        biography: biography,
        imageUrl: imageUrl,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> openChat({
    required String influencerId,
    required String influencerOwner,
    required String currentUsername,
    required String currentUid,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final chatId = await _repo.openOrCreateInfluencerChat(
        influencerId: influencerId,
        influencerOwner: influencerOwner,
        currentUsername: currentUsername,
        currentUid: currentUid,
      );
      final chatState = await _repo.getChatState(
        influencerId: influencerId,
        influencerOwner: influencerOwner,
        currentUsername: currentUsername,
        currentUid: currentUid,
      );
      state = state.copyWith(
        isLoading: false,
        activeChatId: chatId,
        chatState: chatState,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendMessage({
    required String chatId,
    required String sender,
    required String message,
  }) async {
    try {
      await _repo.sendInfluencerMessage(
        chatId: chatId,
        sender: sender,
        message: message,
      );
    } catch (e) {
      debugPrint('Send message error: $e');
    }
  }

  Future<void> markAsRead({
    required String chatId,
    required String username,
  }) async {
    try {
      await _repo.markMessagesAsRead(chatId: chatId, username: username);
    } catch (e) {
      debugPrint('Mark read error: $e');
    }
  }
}

final influencerViewModelProvider =
    NotifierProvider<InfluencerViewModel, InfluencerState>(
  InfluencerViewModel.new,
);
