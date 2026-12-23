import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/repositories/vending_api_client.dart';

/// Repository for inspecting application builds, resolving the best compatible
/// ABI build, and opening streaming APK downloads.
///
/// Provide this repository via `RepositoryProvider<BuildRepository>` for BLoCs
/// handling app detail version info and APK installation flows.
class const BuildRepository({required final VendingApiClient _apiClient}) {
  static const _universalArchitectures = {"universal", "noarch", "all"};

  /// Fetches build metadata by its UUID [buildId].
  Future<AppBuild> getBuildById(String buildId) =>
      _apiClient.getBuildById(buildId);

  /// Fetches a paginated list of builds for [appId], optionally narrowed by
  /// [architecture] and/or [onlyLatest] (latest build per architecture).
  Future<PaginatedList<AppBuild>> getBuildsForApp(
    String appId, {
    String? architecture,
    bool onlyLatest = false,
    int limit = 20,
    int offset = 0,
  }) => _apiClient.getBuildsForApp(
    appId,
    architecture: architecture,
    onlyLatest: onlyLatest,
    limit: limit,
    offset: offset,
  );

  /// Fetches the latest build per architecture for [appId].
  Future<List<AppBuild>> getLatestBuildsForApp(
    String appId, {
    String? architecture,
  }) async {
    final page = await _apiClient.getBuildsForApp(
      appId,
      architecture: architecture,
      onlyLatest: true,
      limit: 100,
    );
    return page.items;
  }

  /// Selects the best latest build for [appId] given [preferredArchitectures]
  /// (for example Android `Build.SUPPORTED_ABIS` ordered by preference).
  ///
  /// When [preferredArchitectures] is empty, returns the build with the highest
  /// `versionCode` (or `null` if the app has no builds). When non-empty, picks
  /// the first matching architecture in preference order, falling back to a
  /// universal build (`universal`, `noarch`, or `all`) if present, or `null` if
  /// no compatible build exists.
  Future<AppBuild?> getLatestBuildForApp(
    String appId, {
    Iterable<String> preferredArchitectures = const [],
  }) async {
    final latestBuilds = await getLatestBuildsForApp(appId);
    return selectBestBuild(
      latestBuilds,
      preferredArchitectures: preferredArchitectures,
    );
  }

  /// Selects the best build from an already-fetched [builds] list given
  /// [preferredArchitectures] (for example Android `Build.SUPPORTED_ABIS`).
  ///
  /// When [preferredArchitectures] is empty, returns the build with the highest
  /// `versionCode` (or `null` if [builds] is empty). When non-empty, picks the
  /// first matching architecture in preference order, falling back to a
  /// universal build (`universal`, `noarch`, or `all`) if present, or `null` if
  /// no compatible build exists.
  static AppBuild? selectBestBuild(
    List<AppBuild> builds, {
    Iterable<String> preferredArchitectures = const [],
  }) {
    if (builds.isEmpty) return null;

    final preferred = [
      for (final architecture in preferredArchitectures)
        if (architecture.trim().isNotEmpty) architecture.trim().toLowerCase(),
    ];
    if (preferred.isEmpty) {
      return builds.reduce(
        (first, second) =>
            first.versionCode >= second.versionCode ? first : second,
      );
    }

    final buildsByArchitecture = <String, AppBuild>{};
    for (final build in builds) {
      final key = build.architecture.toLowerCase();
      final existing = buildsByArchitecture[key];
      if (existing == null || build.versionCode > existing.versionCode) {
        buildsByArchitecture[key] = build;
      }
    }

    for (final architecture in preferred) {
      final match = buildsByArchitecture[architecture];
      if (match != null) return match;
    }

    for (final universal in _universalArchitectures) {
      final match = buildsByArchitecture[universal];
      if (match != null) return match;
    }

    return null;
  }

  /// Returns the direct download URL for [buildId].
  Uri getDownloadUri(String buildId) => _apiClient.getBuildDownloadUri(buildId);

  /// Opens a streaming APK download for [buildId].
  Future<BuildDownload> downloadBuild(String buildId) =>
      _apiClient.downloadBuild(buildId);
}
