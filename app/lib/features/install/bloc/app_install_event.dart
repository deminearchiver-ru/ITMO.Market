part of 'app_install_bloc.dart';

/// Events handled by [AppInstallBloc].
sealed class const AppInstallEvent();

/// Subscribes to live status updates from [PackageInstallRepository].
final class const AppInstallSubscriptionRequested() extends AppInstallEvent;

/// Synchronizes local installed status for the provided Android [packageNames].
final class const AppInstallPackagesSynced({
  required final List<String> packageNames,
}) extends AppInstallEvent;

/// Starts downloading [app], resolving the best latest build from
/// [BuildRepository] when [build] is omitted.
///
/// When [autoInstall] is `true`, [AppInstallBloc] automatically chains
/// `AppInstallInstallRequested` as soon as the download reaches
/// `AppDownloaded`, so installation still proceeds even if the user navigates
/// away mid-download.
final class const AppInstallDownloadRequested({
  required final AppInfo app,
  final AppBuild? build,
  final List<String> preferredArchitectures = const [],
  final bool autoInstall = false,
}) extends AppInstallEvent;

/// Cancels an in-progress download (or dismisses a failed status) for
/// [packageName].
final class const AppInstallDownloadCancelled({
  required final String packageName,
}) extends AppInstallEvent;

/// Installs a downloaded build for [app], using [build] or the previously
/// resolved build when omitted.
final class const AppInstallInstallRequested({
  required final AppInfo app,
  final AppBuild? build,
  final List<String> preferredArchitectures = const [],
}) extends AppInstallEvent;

/// Uninstalls [packageName] from the device.
final class const AppInstallUninstallRequested({
  required final String packageName,
}) extends AppInstallEvent;

/// Attempts to launch the installed [packageName].
///
/// Provide [appName] when available so UI notices can display a friendly label.
final class const AppInstallOpenRequested({
  required final String packageName,
  final String? appName,
}) extends AppInstallEvent;

/// Clears the latest one-off UI [AppInstallNotice] after it has been handled.
final class const AppInstallNoticeDismissed() extends AppInstallEvent;

/// Updates whether the host application is currently in the foreground
/// (`AppLifecycleState.resumed`).
///
/// Android 10+ silently blocks `PackageInstaller` confirmation activities
/// launched from the background, leaving pending install sessions stalled with
/// placeholder icons in the launcher. Auto-installs that finish downloading
/// while backgrounded are deferred until [isForeground] becomes `true`.
final class const AppInstallForegroundChanged({required final bool isForeground})
    extends AppInstallEvent;
