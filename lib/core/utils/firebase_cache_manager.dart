import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// A [CacheManager] that strips ETag-based conditional request headers
/// (`If-None-Match`, `If-Modified-Since`) before every request.
///
/// Firebase Storage does not support conditional HTTP requests and returns
/// 412 Precondition Failed when these headers are present. Using this cache
/// manager prevents the 412 entirely while still caching images locally.
class FirebaseCacheManager extends CacheManager with ImageCacheManager {
  static const _key = 'firebaseImageCache';

  static final FirebaseCacheManager _instance = FirebaseCacheManager._();
  factory FirebaseCacheManager() => _instance;

  FirebaseCacheManager._()
      : super(Config(
          _key,
          fileService: _NoETagHttpFileService(),
        ));
}

/// [HttpFileService] subclass that removes ETag/conditional headers so
/// Firebase Storage never sees them.
class _NoETagHttpFileService extends HttpFileService {
  @override
  Future<FileServiceResponse> get(
    String url, {
    Map<String, String>? headers,
  }) {
    final sanitized = Map<String, String>.from(headers ?? {})
      ..remove('If-None-Match')
      ..remove('If-Modified-Since');
    return super.get(url, headers: sanitized);
  }
}
