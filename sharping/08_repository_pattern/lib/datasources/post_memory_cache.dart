import 'package:clock/clock.dart';
import '../models/post_model.dart';

/// L1 Cache: Fast in-memory storage (RAM) with TTL expiration
class PostMemoryCache {

  PostMemoryCache({this.ttl = const Duration(seconds: 30)});
  List<PostModel>? _cachedPosts;
  DateTime? _lastCachedTime;
  final Duration ttl;

  bool get isValid {
    if (_cachedPosts == null || _lastCachedTime == null) return false;
    return clock.now().difference(_lastCachedTime!) < ttl;
  }

  List<PostModel>? get() {
    if (!isValid) return null;
    return _cachedPosts?.map((e) => e.copyWith(dataSourceOrigin: '⚡ RAM Cache (L1)')).toList();
  }

  void put(List<PostModel> posts) {
    _cachedPosts = List.from(posts);
    _lastCachedTime = clock.now();
  }

  void invalidate() {
    _cachedPosts = null;
    _lastCachedTime = null;
  }
}
