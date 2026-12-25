import 'package:app/data/api/vending_api_client.dart';
import 'package:app/data/models/models.dart';

/// Repository for browsing categories with in-memory time-to-live caching and
/// request deduplication.
///
/// Provide this repository via `RepositoryProvider<CategoryRepository>` and
/// inject it into BLoCs that need category lists or category lookups.
class CategoryRepository({
  required final VendingApiClient _apiClient,
  final Duration _cacheTimeToLive = const Duration(minutes: 5),
  final DateTime Function() _clock = DateTime.now,
}) {
  List<AppCategory>? _cachedCategories;
  DateTime? _cachedAt;
  Future<List<AppCategory>>? _inFlight;
  int _generation = 0;

  bool get _isCacheValid {
    final cached = _cachedCategories;
    final cachedAt = _cachedAt;
    if (cached == null || cachedAt == null) return false;
    return _clock().difference(cachedAt) < _cacheTimeToLive;
  }

  /// Fetches all categories sorted by name (matching the server ordering).
  ///
  /// Returns the cached result while within the cache time-to-live unless
  /// [forceRefresh] is `true`. Concurrent callers share the same in-flight
  /// network request.
  Future<List<AppCategory>> getCategories({bool forceRefresh = false}) {
    if (!forceRefresh && _isCacheValid) {
      return Future.value(_cachedCategories!);
    }
    if (!forceRefresh && _inFlight != null) {
      return _inFlight!;
    }

    final generation = ++_generation;
    final future = _fetchAndCache(generation);
    _inFlight = future;
    return future;
  }

  /// Finds a category by its UUID [id], or returns `null` if none matches.
  Future<AppCategory?> getCategoryById(
    String id, {
    bool forceRefresh = false,
  }) async {
    final categories = await getCategories(forceRefresh: forceRefresh);
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  /// Finds a category by its URL [slug], or returns `null` if none matches.
  Future<AppCategory?> getCategoryBySlug(
    String slug, {
    bool forceRefresh = false,
  }) async {
    final categories = await getCategories(forceRefresh: forceRefresh);
    for (final category in categories) {
      if (category.slug == slug) return category;
    }
    return null;
  }

  /// Clears any cached categories so the next call fetches fresh data.
  void invalidateCache() {
    _generation += 1;
    _cachedCategories = null;
    _cachedAt = null;
    _inFlight = null;
  }

  Future<List<AppCategory>> _fetchAndCache(int generation) async {
    try {
      final categories = await _apiClient.getCategories();
      if (_generation == generation) {
        _cachedCategories = categories;
        _cachedAt = _clock();
      }
      return categories;
    } finally {
      if (_generation == generation) {
        _inFlight = null;
      }
    }
  }
}
