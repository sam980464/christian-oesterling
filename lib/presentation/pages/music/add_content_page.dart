import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/extensions/l10_extension.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/widgets/common/ad_banner_widget.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../widgets/app_footer_widget.dart';
import '../../../widgets/app_header_widget.dart';

class AddContentPage extends StatelessWidget {
  const AddContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          AppHeader(version: 'V1.0'),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppGradients.pageBackground,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    AdBannerWidget(
                      text: l10n.placeholderBanner,
                      style: AdBannerStyle.image,
                      location: AdLocation.addContent1,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.mine,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Playlist section
                    _buildCard(
                      context,
                      title: l10n.playlistOffer,
                      subtitle: l10n.offers,
                      children: [
                        _option(
                          context,
                          Icons.add,
                          l10n.createPlaylist,
                          onTap: () => context.go('/create-playlist'),
                        ),
                        _option(
                          context,
                          Icons.queue_music,
                          l10n.managePlaylists,
                          onTap: () => context.go('/manage-playlists'),
                        ),
                      ],
                    ),
                    AdBannerWidget(
                      text: l10n.placeholderBanner,
                      style: AdBannerStyle.image,
                      location: AdLocation.addContent2,
                    ),

                    // Influencer section
                    _buildCard(
                      context,
                      title: l10n.influencerOffer,
                      subtitle: l10n.promotion,
                      children: [
                        _option(
                          context,
                          Icons.add_circle_outline,
                          l10n.addInfluencer,
                          onTap: () => context.go('/create-influencer'),
                        ),
                        _option(
                          context,
                          Icons.people_outline,
                          l10n.manageInfluencers,
                          onTap: () => context.go('/manage-influencers'),
                        ),
                      ],
                    ),

                    // Song section
                    AdBannerWidget(
                      text: l10n.placeholderBanner,
                      style: AdBannerStyle.image,
                      location: AdLocation.addContent3,
                    ),
                    _buildCard(
                      context,
                      title: l10n.songOffer,
                      subtitle: l10n.offers,
                      children: [
                        _option(context, Icons.add, l10n.addSong),
                        _option(
                          context,
                          Icons.music_note,
                          l10n.manageSongs,
                          onTap: () => debugPrint('manageSongs clicked'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MusicSwipeFooter(activeIndex: 2),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<Widget> children,
    IconData icon = Icons.list,
    Color iconColor = Colors.blue,
  }) {
    return Center(
      child: Container(
        width: context.contentMaxWidth,
        margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(31, 38, 135, 0.25),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: iconColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    IconData icon,
    String text, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
