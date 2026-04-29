import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../domain/repositories/i_chat_repository.dart';

// Unread badge streams
final totalUnreadProvider = StreamProvider.family<int, String>(
  (ref, username) => sl<IChatRepository>().streamTotalUnread(username),
);

final playlistUnreadProvider = StreamProvider.family<int, String>(
  (ref, username) => sl<IChatRepository>().streamPlaylistUnread(username),
);

final influencerUnreadProvider = StreamProvider.family<int, String>(
  (ref, username) => sl<IChatRepository>().streamInfluencerUnread(username),
);

// Messages stream for a chat
final chatMessagesProvider =
    StreamProvider.family<QuerySnapshot<Map<String, dynamic>>, String>(
  (ref, chatId) => sl<IChatRepository>().getMessages(chatId),
);

class ChatState {
  const ChatState({
    this.isSending = false,
    this.error,
  });
  final bool isSending;
  final String? error;

  ChatState copyWith({bool? isSending, String? error}) => ChatState(
        isSending: isSending ?? this.isSending,
        error: error,
      );
}

class ChatViewModel extends Notifier<ChatState> {
  IChatRepository get _repo => sl<IChatRepository>();

  @override
  ChatState build() => const ChatState();

  Future<void> sendMessage({
    required String chatId,
    required String currentUser,
    required String message,
  }) async {
    state = state.copyWith(isSending: true, error: null);
    try {
      await _repo.sendMessage(
        chatId: chatId,
        currentUser: currentUser,
        message: message,
      );
      state = state.copyWith(isSending: false);
    } catch (e) {
      debugPrint('Send message error: $e');
      state = state.copyWith(isSending: false, error: e.toString());
    }
  }

  Future<void> resetUnread(String chatId, String currentUser) async {
    try {
      await _repo.resetUnread(chatId, currentUser);
    } catch (e) {
      debugPrint('Reset unread error: $e');
    }
  }
}

final chatViewModelProvider = NotifierProvider<ChatViewModel, ChatState>(
  ChatViewModel.new,
);
