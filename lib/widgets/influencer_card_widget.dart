import 'package:flutter/material.dart';
import 'package:music_swap/core/utils/responsive.dart';
import 'package:music_swap/widgets/media/cached_image.dart';
import 'package:music_swap/core/widgets/common/chips/count_chip.dart';
import 'package:music_swap/core/widgets/common/chips/platform_chip.dart';
import 'package:music_swap/core/widgets/common/chips/seen_badge_chip.dart';
import 'package:music_swap/core/widgets/common/text/owner_text.dart';

class InfluencerCard extends StatelessWidget {
  final String owner;
  final String title;
  final String platform;
  final int followers;
  final List<String> genres;
  final String imageUrl;
  final bool isSeen;

  const InfluencerCard({
    super.key,
    required this.owner,
    required this.title,
    required this.platform,
    required this.followers,
    required this.genres,
    required this.imageUrl,
    required this.isSeen,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: Responsive.maxContentWidth(context),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white30),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // 🔑 IMPORTANT
            children: [
              /// IMAGE
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: CachedImage(
                      imageUrl: imageUrl,
                      height: Responsive.cardImageHeight(context),
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: SeenBadge(seen: isSeen),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              /// OWNER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: OwnerText(name: owner),
              ),

              const SizedBox(height: 8),

              /// WHITE CONTENT CARD (NO EXPANDED)
              Padding(
                padding: EdgeInsets.all(Responsive.padding(context)),
                child: _content(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Responsive.padding(context)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // 🔑 IMPORTANT
        children: [
          /// TITLE
          Text(
            title,
            style: TextStyle(
              fontSize: Responsive.titleSize(context),
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          /// GENRES (FIRST, WRAP, NEVER OVERFLOW)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: genres.map((g) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  g,
                  style: TextStyle(
                    fontSize: Responsive.bodySize(context),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          /// PLATFORM + FOLLOWERS (WRAP = SAFE)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PlatformChip(label: platform),
              CountChip(
                count: followers,
                text: "Followers",
              ),
            ],
          ),
        ],
      ),
    );
  }
}
