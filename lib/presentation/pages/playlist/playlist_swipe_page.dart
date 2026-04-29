import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/common/ad_banner_widget.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../core/extensions/bottomsheet_extension.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/common/buttons/chat_button.dart';
import '../../../core/widgets/common/buttons/external_link_button.dart';
import '../../../core/widgets/common/buttons/swipe_next_button.dart';
import '../../../core/widgets/common/buttons/swipe_previous_button.dart';
import '../../../core/widgets/common/chips/count_chip.dart';
import '../../../core/widgets/common/chips/exchange_label_chip.dart';
import '../../../core/widgets/common/chips/platform_chip.dart';
import '../../../core/widgets/common/chips/seen_badge_chip.dart';
import '../../../core/widgets/common/text/expandable_preview_text.dart';
import '../../../core/widgets/common/text/genres_text.dart';
import '../../../core/widgets/common/text/owner_text.dart';
import '../../../core/widgets/common/text/title_text.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../domain/repositories/i_chat_repository.dart';
import '../../../domain/repositories/i_playlist_repository.dart';
import '../../../presentation/viewmodels/music_viewmodel.dart';
import '../../../widgets/app_footer_widget.dart';
import '../../../widgets/app_header_widget.dart';
import '../../../widgets/media/cached_image.dart';

class PlaylistSwipePage extends ConsumerStatefulWidget {
  const PlaylistSwipePage({super.key});

  @override
  ConsumerState<PlaylistSwipePage> createState() => _PlaylistSwipePageState();
}

class _PlaylistSwipePageState extends ConsumerState<PlaylistSwipePage> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);

  String? _username;
  bool _loading = true;

  List<String> _paidChats = [];
  final Set<String> _justPaidPlaylists = {};

  int _total = 0;

  String? _selectedGenre;
  String? _selectedPlatform;
  bool? _selectedExchange;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _currentIndexNotifier.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final user = sl<IAuthRepository>().currentUser;
    if (user != null) {
      try {
        final data = await sl<IAuthRepository>().getUserData(user.uid) ?? {};
        _paidChats = List<String>.from(data['paidChats'] ?? []);
        setState(() {
          _username = data['username'] as String?;
          _loading = false;
        });
      } catch (e) {
        debugPrint('Error fetching username: $e');
        setState(() {
          _username = user.email?.split('@').first ?? 'Guest';
          _loading = false;
        });
      }
    } else {
      setState(() {
        _username = 'Guest';
        _loading = false;
      });
    }
  }

  bool _hasPaidForChat(String playlistId) =>
      _paidChats.contains(playlistId) || _justPaidPlaylists.contains(playlistId);

  Stream<QuerySnapshot<Map<String, dynamic>>> _getFilteredPlaylists() {
    return sl<IPlaylistRepository>().streamActivePlaylists(
      genre: _selectedGenre,
      platform: _selectedPlatform,
      exchange: _selectedExchange,
    );
  }

  void _markAsSeen(
    int index,
    String docId,
    List<dynamic>? seenUsers, {
    String? playlistOwner,
  }) {
    if (seenUsers != null && seenUsers.contains(_username)) return;

    Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      if (_currentIndexNotifier.value != index) return;
      if (_username == null) return;

      await sl<IPlaylistRepository>().markPlaylistAsSeen(
        playlistId: docId,
        username: _username!,
      );
    });
  }

  Future<void> _chatWithUser(String playlistOwner, String playlistId) async {
    if (playlistOwner == _username) return;

    final user = sl<IAuthRepository>().currentUser;
    if (user == null) return;

    final playlistRepo = sl<IPlaylistRepository>();

    if (!_paidChats.contains(playlistId)) {
      await playlistRepo.unlockPlaylistChat(
        userId: user.uid,
        playlistId: playlistId,
      );
      setState(() {
        _justPaidPlaylists.add(playlistId);
        _paidChats.add(playlistId);
      });
    }

    final chatId = await playlistRepo.openOrCreatePlaylistChat(
      playlistId: playlistId,
      playlistOwner: playlistOwner,
      currentUsername: _username!,
    );

    if (!mounted) return;
    await _openChatModal(chatId, playlistOwner, playlistId);
  }

  Future<void> _openChatModal(
    String chatId,
    String playlistOwner,
    String playlistId,
  ) async {
    final messageController = TextEditingController();
    final scrollController = ScrollController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.chatBackground,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                top: 12,
                left: 8,
                right: 8,
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Colors.blueGrey,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              playlistOwner,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.white.withValues(alpha: 0.3)),

                  // Messages
                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: sl<IChatRepository>().getMessages(chatId),
                      builder: (ctx, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          );
                        }

                        final messages = snapshot.data!.docs;

                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!scrollController.hasClients) return;
                          if (scrollController.position.hasContentDimensions) {
                            scrollController.jumpTo(
                              scrollController.position.maxScrollExtent,
                            );
                          }
                        });

                        const adEvery = 3;
                        final totalItems =
                            messages.length + messages.length ~/ adEvery;

                        return ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          itemCount: totalItems,
                          itemBuilder: (ctx, index) {
                            if ((index + 1) % (adEvery + 1) == 0) {
                              return AdBannerWidget(
                                text: context.l10n.advertisement,
                                style: AdBannerStyle.image,
                                location: AdLocation.chat,
                                imageHeight: 60,
                              );
                            }
                            final msgIndex = index - index ~/ (adEvery + 1);
                            if (msgIndex >= messages.length) {
                              return const SizedBox.shrink();
                            }
                            final msg = messages[msgIndex].data();
                            final isMe =
                                (msg['sender'] ?? msg['from']) == _username;
                            final text = msg['text'] ?? msg['message'] ?? '';

                            return Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                constraints: const BoxConstraints(maxWidth: 260),
                                decoration: BoxDecoration(
                                  color: isMe
                                      ? const Color(0xFF2563EB)
                                      : Colors.grey.shade300,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(12),
                                    topRight: const Radius.circular(12),
                                    bottomLeft: isMe
                                        ? const Radius.circular(12)
                                        : Radius.zero,
                                    bottomRight: isMe
                                        ? Radius.zero
                                        : const Radius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  text,
                                  style: TextStyle(
                                    color: isMe ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // Input
                  SafeArea(
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: messageController,
                              style: const TextStyle(color: Color.fromARGB(255, 14, 14, 14)),
                              decoration: const InputDecoration(
                                hintText: 'Type a message...',
                                hintStyle: TextStyle(color: Color.fromARGB(153, 141, 138, 138)),
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Colors.white,
                          ),
                          onPressed: () async {
                            final msg = messageController.text.trim();
                            if (msg.isEmpty) return;
                            await sl<IChatRepository>().sendMessage(
                              chatId: chatId,
                              currentUser: _username!,
                              message: msg,
                            );
                            messageController.clear();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openReceivedMessagesModal(String playlistId) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppGradients.chatBackground,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.receivedMessages,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Divider(color: Colors.white.withValues(alpha: 0.3)),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: sl<IPlaylistRepository>().streamChatsForPlaylist(
                    playlistId: playlistId,
                    username: _username!,
                  ),
                  builder: (ctx, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    final chats = snapshot.data!.docs;
                    if (chats.isEmpty) {
                      return Center(
                        child: Text(
                          context.l10n.noMessagesYet,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: chats.length,
                      itemBuilder: (ctx, index) {
                        final chat = chats[index].data();
                        final participants = List<String>.from(
                          chat['participants'] as List,
                        );
                        final sender = participants.firstWhere(
                          (u) => u != _username,
                        );

                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.blueGrey,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(
                            sender,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          subtitle: Text(
                            chat['lastMessage'] as String? ??
                                context.l10n.noMessagesYetFallback,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            _chatWithUser(sender, playlistId);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<Map<String, dynamic>?> _openFilterModal() async {
    final genres = ref.read(genresProvider).valueOrNull ?? [];
    final platforms = ref.read(streamingPlatformsProvider).valueOrNull ?? [];

    if (!mounted) return null;

    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) {
        String? tempGenre = _selectedGenre;
        String? tempPlatform = _selectedPlatform;
        bool? tempExchange = _selectedExchange;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.filterTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black54),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  DropdownButtonFormField<String>(
                    initialValue: tempGenre,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(context.l10n.filterAllGenres),
                      ),
                      ...genres.map(
                        (g) => DropdownMenuItem(
                          value: g.trim(),
                          child: Text(g.trim()),
                        ),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => tempGenre = v),
                    decoration: InputDecoration(
                      labelText: context.l10n.filterGenreLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: tempPlatform,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(context.l10n.filterAllPlatforms),
                      ),
                      ...platforms.map(
                        (p) => DropdownMenuItem(value: p, child: Text(p)),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => tempPlatform = v),
                    decoration: InputDecoration(
                      labelText: context.l10n.filterPlatformLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<bool?>(
                    initialValue: tempExchange,
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(context.l10n.filterAll),
                      ),
                      DropdownMenuItem(
                        value: true,
                        child: Text(context.l10n.filterExchangeAvailable),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text(context.l10n.filterNoExchange),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => tempExchange = v),
                    decoration: InputDecoration(
                      labelText: context.l10n.filterExchangeLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, {
                            'genre': null,
                            'platform': null,
                            'exchange': null,
                          }),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.pink),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            context.l10n.filterReset,
                            style: const TextStyle(color: Colors.pink),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(ctx, {
                            'genre': tempGenre,
                            'platform': tempPlatform,
                            'exchange': tempExchange,
                          }),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          icon: const Icon(
                            Icons.filter_alt,
                            color: Colors.white,
                          ),
                          label: Text(
                            context.l10n.filterDone,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.pageBackground,
        ),
        child: Column(
          children: [
            AppHeader(version: 'V1.0', showAd: false),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getFilteredPlaylists(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) return _noPlaylistCard();

                  if (_currentIndexNotifier.value >= docs.length) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        _currentIndexNotifier.value = 0;
                        _pageController.jumpToPage(0);
                      }
                    });
                  }

                  _total = docs.length;

                  return Column(
                    children: [
                      // Top bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: SizedBox(
                          height: 30,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.arrow_back,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => context.go('/welcome'),
                                  ),
                                ),
                              ),
                              Center(
                                child: Text(
                                  context.l10n.playlistSwiping,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.filter_alt_outlined,
                                      size: 18,
                                      color: Colors.black87,
                                    ),
                                    onPressed: () async {
                                      final result =
                                          await _openFilterModal();
                                      if (result != null) {
                                        setState(() {
                                          _selectedGenre =
                                              result['genre'] as String?;
                                          _selectedPlatform =
                                              result['platform'] as String?;
                                          _selectedExchange =
                                              result['exchange'] as bool?;
                                          _currentIndexNotifier.value = 0;
                                        });
                                        _pageController.jumpToPage(0);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      

                      // Card swipe area
                      Expanded(
                        child: PageView.builder(
                          key: ValueKey(
                            '${_selectedGenre}_${_selectedPlatform}_$_selectedExchange',
                          ),
                          controller: _pageController,
                          itemCount: docs.length,
                          physics: const BouncingScrollPhysics(),
                          onPageChanged: (index) {
                            _currentIndexNotifier.value = index;
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            _markAsSeen(
                              index,
                              docs[index].id,
                              data['seenUsers'] as List?,
                              playlistOwner: data['createdBy'] as String?,
                            );
                          },
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            return _playlistCardFromFirebase(
                              data: data,
                              docId: docs[index].id,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 5),

                      // Chat button
                      ValueListenableBuilder<int>(
                        valueListenable: _currentIndexNotifier,
                        builder: (context, index, _) {
                          final doc = docs[index];
                          final data = doc.data() as Map<String, dynamic>;
                          final owner =
                              data['createdBy'] as String? ??
                              context.l10n.defaultUnknown;

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 3,
                            ),
                            child: SizedBox(
                              height: 40,
                              width: double.infinity,
                              child: ChatButtonContainer(
                                isOwner: owner == _username,
                                alreadyPaid: _hasPaidForChat(doc.id),
                                onOwnerTap: () =>
                                    _openReceivedMessagesModal(doc.id),
                                onChatTap: () =>
                                    _chatWithUser(owner, doc.id),
                              ),
                            ),
                          );
                        },
                      ),

                      // Navigation
                      ValueListenableBuilder<int>(
                        valueListenable: _currentIndexNotifier,
                        builder: (context, index, _) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SwipePreviousButton(
                                      onPressed: index > 0
                                          ? () => _pageController.previousPage(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                curve: Curves.easeOut,
                                              )
                                          : null,
                                    ),
                                    const SizedBox(width: 12),
                                    SwipeNextButton(
                                      onPressed: index < _total - 1
                                          ? () => _pageController.nextPage(
                                                duration: const Duration(
                                                  milliseconds: 300,
                                                ),
                                                curve: Curves.easeOut,
                                              )
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  context.l10n.swipeProfileOf(
                                    index + 1,
                                    _total,
                                  ),
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),
            ),
            MusicSwipeFooter(activeIndex: 0),
          ],
        ),
      ),
    );
  }

  Widget _playlistCardFromFirebase({
    required Map<String, dynamic> data,
    required String docId,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Responsive.maxContentWidth(context),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white30),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    CachedImage(
                      imageUrl: (data['imageUrl'] ?? '').toString().trim(),
                      height: Responsive.cardImageHeight(context),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: SeenBadge(
                        seen: (data['seenUsers'] as List? ?? [])
                            .contains(_username),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OwnerText(
                    name: (data['createdBy'] ?? context.l10n.defaultUnknown)
                        .toString(),
                  ),
                ),
                Flexible(
                  fit: FlexFit.loose,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 12),
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.all(Responsive.padding(context)),
                      child: _cardContent(data),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardContent(Map<String, dynamic> data) {
    final h = MediaQuery.of(context).size.height;
    final isCompact = h <= 700;
    final double gap = isCompact ? 4 : 8;
    final double contentPadding = isCompact ? 10 : 14;

    final bool canExchange = data['songExchange'] == true;
    final List<String> exchangeGenres = List<String>.from(
      data['exchangeGenres'] ?? [],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        contentPadding,
        contentPadding,
        contentPadding,
        contentPadding + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TitleText(
                  text: (data['title'] ?? context.l10n.defaultUntitled)
                      .toString(),
                ),
              ),
              PlatformChip(
                label: (data['platform'] ?? context.l10n.defaultUnknown)
                    .toString(),
              ),
            ],
          ),
          SizedBox(height: gap),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GenresText(
                genres: List<String>.from(data['genres'] ?? []),
              ),
              CountChip(
                count: data['saves'] ?? 0,
                text: context.l10n.labelSaves,
              ),
            ],
          ),
          SizedBox(height: gap),
          ExternalLinkButton(
            label: context.l10n.linkToPlaylist,
            link: data['link'] as String?,
          ),
          SizedBox(height: gap),
          ExchangeLabel(exchange: canExchange),
          if (canExchange && exchangeGenres.isNotEmpty)
            GenresText(genres: exchangeGenres),
          const SizedBox(height: 3),
          if ((data['description'] as String? ?? '').isNotEmpty)
            ExpandablePreviewText(
              text: (data['description'] ?? '').toString(),
              onMorePressed: () {
                final desc = (data['description'] ?? '').toString();
                context.showAppBottomSheet(
                  title: context.l10n.playlistDescriptionLabel,
                  child: Text(
                    desc,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _noPlaylistCard() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: EdgeInsets.all(Responsive.padding(context)),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            const Icon(Icons.music_off, size: 56, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              context.l10n.noPlaylistsFound,
              style: TextStyle(
                fontSize: Responsive.bodySize(context),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.noPlaylistsHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: Responsive.bodySize(context),
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
