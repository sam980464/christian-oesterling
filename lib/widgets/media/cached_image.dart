import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:music_swap/core/utils/firebase_cache_manager.dart';

class CachedImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<CachedImage> createState() => _CachedImageState();
}

class _CachedImageState extends State<CachedImage> {
  // Generated once per widget instance — each new CachedImage gets a unique
  // cb so the browser never has a cached ETag for that exact URL.
  late final String _cb;

  @override
  void initState() {
    super.initState();
    _cb = DateTime.now().millisecondsSinceEpoch.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrl.isEmpty) {
      return _buildAssetImage();
    }

    final Widget image = kIsWeb ? _buildWebImage() : _buildNativeImage();

    if (widget.borderRadius != null) {
      return ClipRRect(borderRadius: widget.borderRadius!, child: image);
    }
    return image;
  }

  Widget _buildWebImage() {
    final uri = Uri.parse(widget.imageUrl);
    final bustedUrl = uri.replace(
      queryParameters: {...uri.queryParameters, 'cb': _cb},
    ).toString();

    return Image.network(
      bustedUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : (widget.placeholder ?? _defaultPlaceholder()),
      errorBuilder: (_, __, ___) => widget.errorWidget ?? _buildAssetImage(),
    );
  }

  Widget _buildNativeImage() {
    return CachedNetworkImage(
      imageUrl: widget.imageUrl,
      cacheManager: FirebaseCacheManager(),
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      fadeInDuration: const Duration(milliseconds: 250),
      fadeOutDuration: const Duration(milliseconds: 150),
      placeholder: (_, __) => widget.placeholder ?? _defaultPlaceholder(),
      errorWidget: (_, __, ___) => widget.errorWidget ?? _buildAssetImage(),
    );
  }

  Widget _defaultPlaceholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey.shade300,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildAssetImage() {
    return Image.asset(
      'assets/images/no-image.jpg',
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
    );
  }
}
