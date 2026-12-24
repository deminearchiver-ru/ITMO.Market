part of 'app_install_bloc.dart';

/// One-off action notification emitted by [AppInstallBloc] for UI feedback
/// (for example toasts or snackbars via `BlocListener`).
@freezed
sealed class AppInstallNotice with _$AppInstallNotice {
  /// The installed app was launched successfully.
  const factory appOpened({required String packageName, String? appName}) =
      AppInstallOpened;

  /// Launching the app failed or the app is not installed.
  const factory appOpenFailed({required String packageName, String? appName}) =
      AppInstallOpenFailed;
}

/// State managed by [AppInstallBloc].
@freezed
abstract class AppInstallState with _$AppInstallState {
  const new _();

  const factory({
    @Default(<String, AppInstallStatus>{})
    Map<String, AppInstallStatus> statuses,
    @Default(<String, AppInstalled>{})
    Map<String, AppInstalled> previousInstalled,
    AppInstallNotice? notice,
  }) = _AppInstallState;

  /// Returns the current [AppInstallStatus] for [packageName], defaulting to
  /// `AppInstallStatus.notInstalled()`.
  AppInstallStatus statusOf(String packageName) =>
      statuses[packageName] ?? const .notInstalled();

  /// Returns the previously installed version metadata for [packageName] while
  /// an in-place update is in progress or has failed, or `null` otherwise.
  AppInstalled? previousInstalledOf(String packageName) =>
      previousInstalled[packageName];

  /// Whether [packageName] is currently undergoing or recovering from an
  /// in-place update over an already-installed version.
  bool isUpdating(String packageName) =>
      previousInstalled.containsKey(packageName);
}
