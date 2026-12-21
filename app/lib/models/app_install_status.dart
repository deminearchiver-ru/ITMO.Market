import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_install_status.freezed.dart';

/// Lifecycle status of an application's APK download and Android installation.
///
/// Designed to match both the mock repository and the future
/// `background_downloader` + `ackpine_android` implementation.
@freezed
sealed class AppInstallStatus with _$AppInstallStatus {
  const new _();

  /// The application is not installed and has no active download or session.
  const factory notInstalled() = AppNotInstalled;

  /// An APK build is currently downloading.
  ///
  /// [progress] is in `0.0..1.0`, or `null` when the total size is unknown.
  const factory downloading({required String buildId, double? progress}) =
      AppDownloading;

  /// The APK build has finished downloading and is ready to install.
  const factory downloaded({required String buildId, required Uri apkUri}) =
      AppDownloaded;

  /// An installation session is currently running.
  const factory installing({required String buildId, double? progress}) =
      AppInstalling;

  /// The application is installed on the device.
  const factory installed({
    String? installedVersionName,
    int? installedVersionCode,
  }) = AppInstalled;

  /// An uninstallation session is currently running.
  const factory uninstalling() = AppUninstalling;

  /// A download, install, or uninstall operation failed.
  const factory failed({required String message}) = AppInstallFailed;

  /// Whether an active async operation (download, install, or uninstall) is in
  /// progress.
  bool get isBusy =>
      this is AppDownloading ||
      this is AppInstalling ||
      this is AppUninstalling;
}
