import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../domain/repositories/i_chat_repository.dart';
import '../influencer/influencer_inbox_tab.dart';
import '../playlist/playlist_swipe_inbox_tab.dart';
import '../../../widgets/app_footer_widget.dart';

class ChatInboxPage extends StatelessWidget {
  final String currentUsername;

  const ChatInboxPage({super.key, required this.currentUsername});

  @override
  Widget build(BuildContext context) {
    final chatRepo = sl<IChatRepository>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.chatBackground,
            ),
          ),
          title: const Text(
            'Chats',
            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
          ),
          centerTitle: true,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              // Playlist tab with unread badge
              StreamBuilder<int>(
                stream: chatRepo.streamPlaylistUnread(currentUsername),
                builder: (context, snapshot) {
                  final unread = snapshot.data ?? 0;
                  return Tab(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Text('Playlist'),
                        if (unread > 0)
                          Positioned(
                            right: -18,
                            top: -8,
                            child: _badge(unread),
                          ),
                      ],
                    ),
                  );
                },
              ),

              // Influencer tab with unread badge
              StreamBuilder<int>(
                stream: chatRepo.streamInfluencerUnread(currentUsername),
                builder: (context, snapshot) {
                  final unread = snapshot.data ?? 0;
                  return Tab(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Text('Influencer'),
                        if (unread > 0)
                          Positioned(
                            right: -18,
                            top: -8,
                            child: _badge(unread),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF9C27B0),
                    Color(0xFF2196F3),
                    Color(0xFF00BCD4),
                  ],
                ),
              ),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: TabBarView(
                children: [
                  PlaylistSwipeInboxTab(currentUser: currentUsername),
                  InfluencerInboxTab(currentUsername: currentUsername),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: MusicSwipeFooter(activeIndex: 1),
      ),
    );
  }

  Widget _badge(int unread) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      child: Text(
        unread > 99 ? '99+' : unread.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
