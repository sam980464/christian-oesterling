import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_gradients.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/widgets/common/ad_banner_widget.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../domain/repositories/i_influencer_repository.dart';
import '../../../domain/repositories/i_playlist_repository.dart';
import '../../../widgets/category_card_widget.dart';

class MusicSwipePage extends StatelessWidget {
  const MusicSwipePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.pageBackground,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    : 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  AdBannerWidget(
                    text: context.l10n.placeholderBanner,
                    style: AdBannerStyle.image,
                    location: AdLocation.musicSwipe1,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.musicSwipeTitle,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.chooseCategory,
                    style: const TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  const SizedBox(height: 24),

                  // Playlist card
                  _cardWrapper(
                    context: context,
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: sl<IPlaylistRepository>()
                          .streamActivePlaylists(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return _loadingPlaylistCard();
                        }
                        if (!snapshot.hasData ||
                            snapshot.data!.docs.isEmpty) {
                          return _emptyPlaylistCard();
                        }
                        final count = snapshot.data!.docs.length;
                        return CategoryCard(
                          iconWidget: SvgPicture.asset(
                            'assets/icons/list.svg',
                            width: 26,
                            height: 26,
                            // ignore: deprecated_member_use
                            color: Colors.blue,
                          ),
                          title: context.l10n.playlistSwiping,
                          subtitle: context.l10n.discoverPlaylists,
                          countLabel:
                              '$count ${context.l10n.available}',
                          color: Colors.blue,
                          onTap: () => context.go('/playlist-swipe'),
                        );
                      },
                    ),
                  ),

                  // Influencer card
                  _cardWrapper(
                    context: context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdBannerWidget(
                          text: context.l10n.placeholderBanner,
                          style: AdBannerStyle.image,
                          location: AdLocation.musicSwipe2,
                        ),
                        FutureBuilder<int>(
                          future: sl<IInfluencerRepository>()
                              .getTotalInfluencersCount(),
                          builder: (context, snapshot) {
                            final count = snapshot.data ?? 0;
                            return CategoryCard(
                              iconWidget: const Icon(
                                Icons.people_alt,
                                size: 26,
                                color: Colors.orange,
                              ),
                              title: context.l10n.influencerOffers,
                              subtitle: context.l10n.discoverInfluencers,
                              countLabel:
                                  '$count ${context.l10n.available}',
                              color: Colors.orange,
                              onTap: count > 0
                                  ? () => context.go('/influencer-swipe')
                                  : null,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Songs card
                  _cardWrapper(
                    context: context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AdBannerWidget(
                          text: context.l10n.placeholderBanner,
                          style: AdBannerStyle.image,
                          location: AdLocation.musicSwipe3,
                        ),
                        CategoryCard(
                          iconWidget: const Icon(
                            Icons.music_note,
                            size: 26,
                            color: Colors.green,
                          ),
                          title: context.l10n.songOffers,
                          subtitle: context.l10n.discoverSongs,
                          countLabel: context.l10n.comingSoon,
                          color: Colors.green,
                          onTap: () => debugPrint('Songs tapped'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _cardWrapper({
    required BuildContext context,
    required Widget child,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
        child: child,
      ),
    );
  }

  static Widget _loadingPlaylistCard() {
    return CategoryCard(
      iconWidget: SvgPicture.asset(
        'assets/icons/list.svg',
        width: 26,
        height: 26,
        // ignore: deprecated_member_use
        color: Colors.blue,
      ),
      title: 'Playlist Swiping',
      subtitle: 'Entdecke kuratierte Playlists',
      countLabel: '...',
      color: Colors.blue,
      onTap: () {},
    );
  }

  static Widget _emptyPlaylistCard() {
    return CategoryCard(
      iconWidget: SvgPicture.asset(
        'assets/icons/list.svg',
        width: 26,
        height: 26,
        // ignore: deprecated_member_use
        color: Colors.blue,
      ),
      title: 'Playlist Swiping',
      subtitle: 'Entdecke kuratierte Playlists',
      countLabel: '0 verfügbar',
      color: Colors.blue,
      onTap: () {},
    );
  }
}
