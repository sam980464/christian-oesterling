import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_collections.dart';
import '../core/router/app_router.dart';
import '../core/widgets/common/chat_notification_banner.dart';

/// Listens to Firestore chats in real-time and shows a WhatsApp-style
/// overlay banner when a new message arrives for the current user.
class InAppChatNotificationService {
  InAppChatNotificationService._();

  // ── Firestore subscriptions ─────────────────────────────────────────────
  static StreamSubscription<QuerySnapshot>? _playlistSub;
  static StreamSubscription<QuerySnapshot>? _influencerSub;

  /// Tracks last-known unread count per chatId to detect increases.
  static final Map<String, int> _prevUnreadCounts = {};

  /// Tracks which collections have received their first snapshot (seed).
  static final Set<String> _seeded = {};

  /// Set by chat pages so we don't notify for the currently open chat.
  static String? activeChatId;

  // ── Overlay state ───────────────────────────────────────────────────────
  static OverlayEntry? _currentEntry;
  static final GlobalKey<ChatNotificationBannerState> _bannerKey =
      GlobalKey<ChatNotificationBannerState>();
  static Timer? _autoHideTimer;

  // ── Public API ──────────────────────────────────────────────────────────

  /// Start listening for new messages for [username].
  /// Call when the user logs in.
  static void startListening(String username) {
    stopListening();
    final firestore = FirebaseFirestore.instance;

    _playlistSub = firestore
        .collection(AppCollections.chats)
        .where('participants', arrayContains: username)
        .snapshots()
        .listen(
          (snap) => _handleSnapshot(snap, username, 'playlist'),
        );

    _influencerSub = firestore
        .collection(AppCollections.influencerChats)
        .where('participants', arrayContains: username)
        .snapshots()
        .listen(
          (snap) => _handleSnapshot(snap, username, 'influencer'),
        );
  }

  /// Cancel all listeners and dismiss any visible banner.
  /// Call when the user logs out.
  static void stopListening() {
    _playlistSub?.cancel();
    _influencerSub?.cancel();
    _playlistSub = null;
    _influencerSub = null;
    _prevUnreadCounts.clear();
    _seeded.clear();
    _dismissCurrent();
  }

  // ── Internal ────────────────────────────────────────────────────────────

  static void _handleSnapshot(
    QuerySnapshot snapshot,
    String username,
    String collectionKey,
  ) {
    if (!_seeded.contains(collectionKey)) {
      // First snapshot: seed prev counts so we don't spam old notifications.
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final unread = Map<String, dynamic>.from(data['unreadCount'] ?? {});
        _prevUnreadCounts[doc.id] = (unread[username] ?? 0) as int;
      }
      _seeded.add(collectionKey);
      return;
    }

    for (final change in snapshot.docChanges) {
      if (change.type == DocumentChangeType.removed) continue;

      final data = change.doc.data() as Map<String, dynamic>;
      final chatId = change.doc.id;
      final unread = Map<String, dynamic>.from(data['unreadCount'] ?? {});

      final currentUnread = (unread[username] ?? 0) as int;
      final prevUnread = _prevUnreadCounts[chatId] ?? 0;
      final lastSender = data['lastMessageSender'] as String?;
      final lastMessage = (data['lastMessage'] as String?) ?? '';

      _prevUnreadCounts[chatId] = currentUnread;

      // Show only if: unread increased AND sender isn't us AND not in that chat
      if (currentUnread > prevUnread &&
          lastSender != null &&
          lastSender != username &&
          chatId != activeChatId &&
          lastMessage.isNotEmpty) {
        _show(senderName: lastSender, message: lastMessage);
      }
    }
  }

  static void _show({
    required String senderName,
    required String message,
  }) {
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;

    // Dismiss any existing banner immediately (no animation) before showing new one
    _dismissCurrent(animated: false);

    _currentEntry = OverlayEntry(
      builder: (_) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: ChatNotificationBanner(
          key: _bannerKey,
          senderName: senderName,
          message: message,
          onTap: () {
            _dismissCurrent(animated: false);
            appRouter.go('/chat-inbox');
          },
          onDismissed: () {
            _currentEntry?.remove();
            _currentEntry = null;
          },
        ),
      ),
    );

    overlay.insert(_currentEntry!);

    // Auto-hide after 4 seconds
    _autoHideTimer = Timer(const Duration(seconds: 4), () {
      _bannerKey.currentState?.dismiss();
    });
  }

  static void _dismissCurrent({bool animated = true}) {
    _autoHideTimer?.cancel();
    _autoHideTimer = null;

    if (animated) {
      _bannerKey.currentState?.dismiss();
    } else {
      _currentEntry?.remove();
      _currentEntry = null;
    }
  }
}
