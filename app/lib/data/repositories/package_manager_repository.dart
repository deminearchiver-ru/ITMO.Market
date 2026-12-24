import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:flutter/foundation.dart';

/// Domain repository wrapping Android's `PackageManager` API via the
/// `android_package_installer_manager` JNI plugin.
///
/// All query methods execute synchronously over JNI on Android and degrade
/// safely on non-Android platforms (such as host tests or desktop previews).
abstract interface class PackageManagerRepository {
  /// Whether Android package management APIs are available on this host.
  bool get isSupported;

  /// Supported device ABIs in preference order (`Build.SUPPORTED_ABIS`), or an
  /// empty list on non-Android platforms.
  List<String> get supportedArchitectures;

  /// Whether this app is allowed to request package installations.
  bool canRequestPackageInstalls();

  /// Opens Android's "Install unknown apps" settings screen for this app.
  bool openInstallUnknownAppsSettings();

  /// Returns the app's writable private Android cache directory path, or
  /// `null` on non-Android platforms.
  String? getCacheDirectoryPath();

  /// Retrieves [PackageInfo] for [packageName], or `null` if not installed or
  /// unavailable.
  PackageInfo? getPackageInfo(String packageName, {PackageInfoFlags? flags});

  /// Whether [packageName] is currently installed and visible to this app.
  bool isPackageInstalled(String packageName);

  /// Returns all installed packages visible to this application.
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags});

  /// Returns the localized application label for [packageName], or `null`.
  String? getApplicationLabel(String packageName);

  /// Returns encoded icon bytes for [packageName], or `null`.
  Uint8List? getApplicationIcon(
    String packageName, {
    BitmapCompressFormat format = .png,
    int quality = 100,
  });

  /// Returns [InstallSourceInfo] for [packageName] (Android 11+ / API 30+), or
  /// `null`.
  InstallSourceInfo? getInstallSourceInfo(String packageName);

  /// Launches the main launcher activity for [packageName].
  bool openApp(String packageName);

  /// Launches the Android TV Leanback launcher activity for [packageName].
  bool launchLeanback(String packageName);
}

/// Real Android implementation of [PackageManagerRepository] backed by
/// [AndroidPackageManager].
class AndroidPackageManagerRepository implements PackageManagerRepository {
  new({this._packageManager = .instance, bool? isAndroidPlatform})
    : _isAndroid =
          isAndroidPlatform ?? (!kIsWeb && defaultTargetPlatform == .android);

  final AndroidPackageManager _packageManager;
  final bool _isAndroid;

  List<String>? _cachedAbis;
  String? _cachedCacheDir;

  @override
  bool get isSupported => _isAndroid;

  @override
  List<String> get supportedArchitectures {
    if (!_isAndroid) return const [];
    final cached = _cachedAbis;
    if (cached != null) return cached;
    final abis = _runSafe(_packageManager.getSupportedAbis) ?? const <String>[];
    if (abis.isNotEmpty) {
      _cachedAbis = List.unmodifiable(abis);
    }
    return _cachedAbis ?? const [];
  }

  @override
  bool canRequestPackageInstalls() =>
      _isAndroid &&
      (_runSafe(_packageManager.canRequestPackageInstalls) ?? false);

  @override
  bool openInstallUnknownAppsSettings() =>
      _isAndroid &&
      (_runSafe(_packageManager.openInstallUnknownAppsSettings) ?? false);

  @override
  String? getCacheDirectoryPath() {
    if (!_isAndroid) return null;
    final cached = _cachedCacheDir;
    if (cached != null) return cached;
    final path = _runSafe(_packageManager.getCacheDirectoryPath);
    if (path != null && path.isNotEmpty) {
      _cachedCacheDir = path;
    }
    return _cachedCacheDir;
  }

  @override
  PackageInfo? getPackageInfo(String packageName, {PackageInfoFlags? flags}) {
    if (!_isAndroid) return null;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return null;
    return _runSafe(
      () => _packageManager.getPackageInfo(packageName: trimmed, flags: flags),
    );
  }

  @override
  bool isPackageInstalled(String packageName) =>
      getPackageInfo(packageName) != null;

  @override
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) {
    if (!_isAndroid) return const [];
    return _runSafe(() => _packageManager.getInstalledPackages(flags: flags)) ??
        const [];
  }

  @override
  String? getApplicationLabel(String packageName) {
    if (!_isAndroid) return null;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return null;
    return _runSafe(
      () => _packageManager.getApplicationLabel(packageName: trimmed),
    );
  }

  @override
  Uint8List? getApplicationIcon(
    String packageName, {
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) {
    if (!_isAndroid) return null;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return null;
    return _runSafe(
      () => _packageManager.getApplicationIcon(
        packageName: trimmed,
        format: format,
        quality: quality,
      ),
    );
  }

  @override
  InstallSourceInfo? getInstallSourceInfo(String packageName) {
    if (!_isAndroid) return null;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return null;
    return _runSafe(
      () => _packageManager.getInstallSourceInfo(packageName: trimmed),
    );
  }

  @override
  bool openApp(String packageName) {
    if (!_isAndroid) return false;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return false;
    return _runSafe(() => _packageManager.openApp(trimmed)) ?? false;
  }

  @override
  bool launchLeanback(String packageName) {
    if (!_isAndroid) return false;
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) return false;
    return _runSafe(() => _packageManager.launchLeanback(trimmed)) ?? false;
  }

  static T? _runSafe<T extends Object>(T? Function() action) {
    try {
      return action();
    } on AndroidPackageException {
      return null;
    } on UnimplementedError {
      return null;
    }
  }
}
