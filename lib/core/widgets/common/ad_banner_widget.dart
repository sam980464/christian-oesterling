import 'package:flutter/material.dart';

import '../../../core/di/service_locator.dart';
import '../../../widgets/media/cached_image.dart';
import '../../../domain/entities/ad_entity.dart';
import '../../../domain/repositories/i_ad_repository.dart';

enum AdBannerStyle { primary, inline, image }

class AdBannerWidget extends StatelessWidget {
  final String text;
  final AdBannerStyle style;
  final List<Color> gradientColors;
  final double maxWidth;
  final double imageHeight;
  final AdLocation location;

  const AdBannerWidget({
    super.key,
    required this.text,
    this.style = AdBannerStyle.primary,
    this.gradientColors = const [Color(0xFFAB47BC), Color(0xFF7E57C2)],
    this.maxWidth = 640,
    this.imageHeight = 72,
    this.location = AdLocation.all,
  });

  @override
  Widget build(BuildContext context) {
    return switch (style) {
      AdBannerStyle.primary => _PrimaryAdBanner(
          text: text,
          gradientColors: gradientColors,
          maxWidth: maxWidth,
        ),
      AdBannerStyle.inline => _InlineAdBanner(text: text),
      AdBannerStyle.image => _FirestoreImageBanner(
          location: location,
          maxWidth: maxWidth,
          height: imageHeight,
          placeholderText: text,
          gradientColors: gradientColors,
        ),
    };
  }
}

// ─── Firestore-backed image banner ───────────────────────────────────────────

class _FirestoreImageBanner extends StatelessWidget {
  final AdLocation location;
  final double maxWidth;
  final double height;
  final String placeholderText;
  final List<Color> gradientColors;

  const _FirestoreImageBanner({
    required this.location,
    required this.maxWidth,
    required this.height,
    required this.placeholderText,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AdEntity>>(
      stream: sl<IAdRepository>().streamAdsForLocation(location),
      builder: (context, snapshot) {
        final ad = snapshot.data?.isNotEmpty == true ? snapshot.data!.first : null;
        if (ad == null) {
          return _PrimaryAdBanner(
            text: placeholderText,
            gradientColors: gradientColors,
            maxWidth: maxWidth,
          );
        }
        return _ImageAdBanner(ad: ad, maxWidth: maxWidth, height: height);
      },
    );
  }
}

// ─── Image Banner UI ─────────────────────────────────────────────────────────

class _ImageAdBanner extends StatelessWidget {
  final AdEntity? ad;
  final double maxWidth;
  final double height;

  const _ImageAdBanner({
    required this.ad,
    required this.maxWidth,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = ad?.imageUrl.isNotEmpty == true;
    // Stable random seed per ad (or fallback seed when no ad)
    final seed = ad?.id ?? 'placeholder';
    final randomImageUrl =
        'https://picsum.photos/seed/$seed/640/72';

    return LayoutBuilder(builder: (context, constraints) {
      final width =
          constraints.maxWidth > maxWidth ? maxWidth : constraints.maxWidth;
      return Center(
        child: Container(
          width: width,
          height: height,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasImage
                    ? CachedImage(
                        imageUrl: ad!.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: Image.network(randomImageUrl, fit: BoxFit.cover),
                      )
                    : Image.network(randomImageUrl, fit: BoxFit.cover),
              ),
              if (hasImage && ad!.title.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(8)),
                    ),
                    child: Text(
                      ad!.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              Positioned(
                top: 4,
                right: 4,
                child: _AdLabel(),
              ),
            ],
          ),
        ),
      );
    });
  }

}

// ─── Primary Banner ──────────────────────────────────────────────────────────

class _PrimaryAdBanner extends StatelessWidget {
  final String text;
  final List<Color> gradientColors;
  final double maxWidth;

  const _PrimaryAdBanner({
    required this.text,
    required this.gradientColors,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width =
          constraints.maxWidth > maxWidth ? maxWidth : constraints.maxWidth;
      return Center(
        child: Container(
          width: width,
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradientColors),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(text,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ),
              _AdLabel(),
            ],
          ),
        ),
      );
    });
  }
}

// ─── Inline Banner ───────────────────────────────────────────────────────────

class _InlineAdBanner extends StatelessWidget {
  final String text;
  const _InlineAdBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8, left: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 14)),
          ),
          _AdLabel(),
        ],
      ),
    );
  }
}

// ─── AD Label Badge ──────────────────────────────────────────────────────────

class _AdLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.5), width: 0.8),
      ),
      child: const Text('AD',
          style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5)),
    );
  }
}
