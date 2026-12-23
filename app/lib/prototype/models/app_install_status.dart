import 'package:flutter/foundation.dart';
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
  @Assert(
    "progress == null || (progress >= 0.0 && progress <= 1.0)",
    "progress must be within 0.0..1.0",
  )
  const factory downloading({
    /// UUID of the build currently being downloaded.
    required String buildId,

    /// Normalized download progress in `0.0..1.0`, or `null` when
    /// indeterminate.
    double? progress,
  }) = AppDownloading;

  /// The APK build has finished downloading and is ready to install.
  const factory downloaded({
    /// UUID of the downloaded build.
    required String buildId,

    /// Local file or content URI pointing to the downloaded APK.
    required Uri apkUri,
  }) = AppDownloaded;

  /// An installation session is currently running.
  @Assert(
    "progress == null || (progress >= 0.0 && progress <= 1.0)",
    "progress must be within 0.0..1.0",
  )
  const factory installing({
    /// UUID of the build currently being installed.
    required String buildId,

    /// Normalized installation progress in `0.0..1.0`, or `null` when
    /// indeterminate.
    double? progress,
  }) = AppInstalling;

  /// The application is installed on the device.
  const factory installed({
    /// Human-readable installed version name, if reported by the host OS.
    String? installedVersionName,

    /// Monotonic installed Android version code, if reported by the host OS.
    int? installedVersionCode,
  }) = AppInstalled;

  /// An uninstallation session is currently running.
  const factory uninstalling() = AppUninstalling;

  /// A download, install, or uninstall operation failed.
  const factory failed({
    /// Human-readable error message describing the failure.
    required String message,
  }) = AppInstallFailed;

  /// Whether an active async operation (download, install, or uninstall) is in
  /// progress.
  bool get isBusy => switch (this) {
    AppDownloading() || AppInstalling() || AppUninstalling() => true,
    AppNotInstalled() ||
    AppDownloaded() ||
    AppInstalled() ||
    AppInstallFailed() => false,
  };
}
