import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/extensions/bottomsheet_extension.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/common/buttons/chat_button.dart';
import '../../../core/widgets/common/buttons/swipe_next_button.dart';
import '../../../core/widgets/common/buttons/swipe_previous_button.dart';
import '../../../core/widgets/common/chips/count_chip.dart';
import '../../../core/widgets/common/chips/platform_chip.dart';
import '../../../core/widgets/common/chips/seen_badge_chip.dart';
import '../../../core/widgets/common/text/expandable_preview_text.dart';
import '../../../core/widgets/common/text/genres_text.dart';
import '../../../core/widgets/common/text/owner_text.dart';
import '../../../core/widgets/common/text/title_text.dart';
import '../../../domain/repositories/i_auth_repository.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import '../../../widgets/app_footer_widget.dart';
import '../../../widgets/app_header_widget.dart';
import '../../../widgets/media/cached_image.dart';
import './influencer_chat_page.dart';
import './influencer_inbox_page.dart';

class InfluencerSwipePage extends ConsumerStatefulWidget {
  const InfluencerSwipePage({super.key});

  @override
  ConsumerState<InfluencerSwipePage> createState() =>
      _InfluencerSwipePageState();
}

class _InfluencerSwipePageState extends ConsumerState<InfluencerSwipePage> {
  List<String> _paidInfluencers = [];
  final Set<String> _justPaidInfluencers = {};
  final Set<String> _locallySeen = {};

  final PageController _pageController = PageController();
  final ValueNotifier<int> _pageIndex = ValueNotifier(0);

  String? _username;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pageIndex.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = sl<IAuthRepository>().currentUser;
    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    final data = await sl<IAuthRepository>().getUserData(user.uid) ?? {};

    setState(() {
      _username = data['username'] as String?;
      _paidInfluencers = List<String>.from(data['paidInfluencers'] ?? []);
      _loading = false;
    });
  }

  bool _hasPaidForInfluencer(String influencerId) =>
      _paidInfluencers.contains(influencerId) ||
      _justPaidInfluencers.contains(influencerId);

  void _goToNext(int total) {
    if (_pageIndex.value < total - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _goToPrevious() {
    if (_pageIndex.value > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _handleInfluencerSeen(String influencerId) async {
    if (_username == null || _locallySeen.contains(influencerId)) return;
    _locallySeen.add(influencerId);
    await sl<IInfluencerRepository>().markInfluencerAsSeen(
      influencerId: influencerId,
      username: _username!,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppGradients.pageBackground,
        ),
        child: Column(
          children: [
            AppHeader(version: 'V1.0'),
            _buildTopBar(),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: sl<IInfluencerRepository>().streamActiveInfluencers(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) return _noInfluencerCard();

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_pageIndex.value == 0) {
                      _handleInfluencerSeen(docs[0].id);
                    }
                  });

                  return Column(
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: docs.length,
                          onPageChanged: (index) {
                            _pageIndex.value = index;
                            _handleInfluencerSeen(docs[index].id);
                          },
                          itemBuilder: (context, index) {
                            final data = docs[index].data();
                            return _influencerCardFromFirebase(
                              data: data,
                              docId: docs[index].id,
                            );
                          },
                        ),
                      ),

                      // Chat button
                      ValueListenableBuilder<int>(
                        valueListenable: _pageIndex,
                        builder: (context, index, _) {
                          final doc = docs[index];
                          final data = doc.data();
                          final influencerId = doc.id;
                          final influencerOwner =
                              data['createdBy'] as String? ?? '';

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: SizedBox(
                              height: 44,
                              width: double.infinity,
                              child: ChatButtonContainer(
                                isOwner: influencerOwner == _username,
                                alreadyPaid:
                                    _hasPaidForInfluencer(influencerId),
                                onOwnerTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => InfluencerInboxPage(
                                      currentUsername: _username!,
                                    ),
                                  ),
                                ),
                                onChatTap: () async {
                                  final authRepo = sl<IAuthRepository>();
                                  final influencerRepo =
                                      sl<IInfluencerRepository>();
                                  final user = authRepo.currentUser;
                                  if (user == null) return;

                                  final navigator = Navigator.of(context);

                                  final chatId = await influencerRepo
                                      .openOrCreateInfluencerChat(
                                    influencerId: influencerId,
                                    influencerOwner: influencerOwner,
                                    currentUsername: _username!,
                                    currentUid: user.uid,
                                  );

                                  if (!mounted) return;
                                  navigator.push(
                                    MaterialPageRoute(
                                      builder: (_) => InfluencerChatPage(
                                        chatId: chatId,
                                        currentUsername: _username!,
                                        influencerOwner: influencerOwner,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),

                      // Navigation buttons
                      ValueListenableBuilder<int>(
                        valueListenable: _pageIndex,
                        builder: (context, index, _) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SwipePreviousButton(
                                      onPressed:
                                          index > 0 ? _goToPrevious : null,
                                    ),
                                    const SizedBox(width: 12),
                                    SwipeNextButton(
                                      onPressed: index < docs.length - 1
                                          ? () => _goToNext(docs.length)
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.l10n.swipeProfileOf(
                                    index + 1,
                                    docs.length,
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

                      const SizedBox(height: 12),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 0),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                  icon: const Icon(Icons.arrow_back, size: 14, color: Colors.white),
                  onPressed: () => context.go('/welcome'),
                ),
              ),
            ),
            Text(
              context.l10n.influencerSwipeTitle,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noInfluencerCard() {
    return Center(
      child: Text(
        context.l10n.noInfluencersFound,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _influencerCardFromFirebase({
    required Map<String, dynamic> data,
    required String docId,
  }) {
    final List<String> genres = data['genre'] is List
        ? List<String>.from(data['genre'] as List)
        : data['genre'] is String
            ? [data['genre'] as String]
            : [];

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
                      imageUrl: (data['imageUrl'] ?? '').toString(),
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
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: OwnerText(
                    name: (data['createdBy'] ?? context.l10n.defaultUnknown)
                        .toString(),
                  ),
                ),
                Expanded(child: _influencerCardContent(data, genres)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _influencerCardContent(
    Map<String, dynamic> data,
    List<String> genres,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Responsive.padding(context)),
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
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: GenresText(genres: genres)),
              CountChip(
                count: data['followers'] ?? 0,
                text: context.l10n.labelFollowers,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExpandablePreviewText(
            text: (data['biography'] ?? '').toString(),
            onMorePressed: () {
              final bio = (data['biography'] ?? '').toString();
              context.showAppBottomSheet(
                title: context.l10n.influencerBioLabel,
                child: Text(
                  bio,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
