import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ackpine_default.dart';
import 'models/capabilities.dart';
import 'models/failures.dart';
import 'models/install_parameters.dart';
import 'models/logger.dart';
import 'models/session_state.dart';
import 'models/uninstall_parameters.dart';

/// Platform interface for the basic flavor of Ackpine.
///
/// Platform-specific implementations should extend this class rather than
/// implement it, as new methods may be added in future versions.
abstract class AckpinePlatform extends PlatformInterface {
  /// Constructs an [AckpinePlatform].
  new() : super(token: _token);

  static final Object _token = Object();

  static AckpinePlatform _instance = AckpineDefault();

  /// The default instance of [AckpinePlatform] to use.
  ///
  /// Defaults to [AckpineDefault] on non-Android platforms and unregistered
  /// isolates, throwing [UnimplementedError] for all operations. On Android,
  /// Flutter automatically registers `AckpineAndroid` on the root isolate.
  static AckpinePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [AckpinePlatform] when they register
  /// themselves.
  static set instance(AckpinePlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }

  // --- Global Ackpine API ---

  /// Deletes Ackpine's notification channel if created.
  void deleteNotificationChannel() {
    throw UnimplementedError(
      "deleteNotificationChannel() has not been implemented.",
    );
  }

  /// Enables Ackpine's built-in Android Logcat logger.
  void enableLogcatLogger() {
    throw UnimplementedError("enableLogcatLogger() has not been implemented.");
  }

  /// Registers a custom [logger] for Ackpine runtime events, or passes `null`
  /// to disable logging.
  void setLogger(AckpineLogger? logger) {
    throw UnimplementedError("setLogger() has not been implemented.");
  }

  // --- Capabilities API ---

  /// Queries Ackpine's basic-flavor capabilities for [installerType].
  InstallerCapabilities getInstallerCapabilities(InstallerType installerType) {
    throw UnimplementedError(
      "getInstallerCapabilities() has not been implemented.",
    );
  }

  /// Queries Ackpine's basic-flavor capabilities for [uninstallerType].
  UninstallerCapabilities getUninstallerCapabilities(
    UninstallerType uninstallerType,
  ) {
    throw UnimplementedError(
      "getUninstallerCapabilities() has not been implemented.",
    );
  }

  // --- PackageInstaller API ---

  /// Creates a new install session and returns its UUID string.
  String createInstallSession(InstallParameters parameters) {
    throw UnimplementedError(
      "createInstallSession() has not been implemented.",
    );
  }

  /// Looks up a previously created install session by [sessionId], returning
  /// its UUID string if found or `null` otherwise.
  Future<String?> getInstallSession(String sessionId) {
    throw UnimplementedError("getInstallSession() has not been implemented.");
  }

  /// Returns UUID strings of all persisted install sessions, or only active
  /// sessions when [activeOnly] is `true`.
  Future<List<String>> getInstallSessions({bool activeOnly = false}) {
    throw UnimplementedError("getInstallSessions() has not been implemented.");
  }

  /// Whether the install session identified by [sessionId] is currently active.
  bool isInstallSessionActive(String sessionId) {
    throw UnimplementedError(
      "isInstallSessionActive() has not been implemented.",
    );
  }

  /// Whether the install session identified by [sessionId] has completed.
  bool isInstallSessionCompleted(String sessionId) {
    throw UnimplementedError(
      "isInstallSessionCompleted() has not been implemented.",
    );
  }

  /// Whether the install session identified by [sessionId] was cancelled.
  bool isInstallSessionCancelled(String sessionId) {
    throw UnimplementedError(
      "isInstallSessionCancelled() has not been implemented.",
    );
  }

  /// Launches the install session identified by [sessionId].
  bool launchInstallSession(String sessionId) {
    throw UnimplementedError(
      "launchInstallSession() has not been implemented.",
    );
  }

  /// Commits the install session identified by [sessionId].
  bool commitInstallSession(String sessionId) {
    throw UnimplementedError(
      "commitInstallSession() has not been implemented.",
    );
  }

  /// Cancels the install session identified by [sessionId].
  void cancelInstallSession(String sessionId) {
    throw UnimplementedError(
      "cancelInstallSession() has not been implemented.",
    );
  }

  /// Watches lifecycle state transitions of the install session identified by
  /// [sessionId] passively (without driving `launch`/`commit`).
  Stream<SessionState<InstallFailure>> watchInstallSessionState(
    String sessionId,
  ) {
    throw UnimplementedError(
      "watchInstallSessionState() has not been implemented.",
    );
  }

  /// Drives the lifecycle of the install session identified by [sessionId]
  /// (`launch` / `commit`) until completion and returns its terminal result,
  /// or throws `SessionCancelledException` if cancelled.
  Future<SessionCompletedState<InstallFailure>> awaitInstallSession(
    String sessionId,
  ) {
    throw UnimplementedError("awaitInstallSession() has not been implemented.");
  }

  /// Watches progress updates for the install session identified by
  /// [sessionId].
  Stream<SessionProgress> watchInstallSessionProgress(String sessionId) {
    throw UnimplementedError(
      "watchInstallSessionProgress() has not been implemented.",
    );
  }

  // --- PackageUninstaller API ---

  /// Creates a new uninstall session and returns its UUID string.
  String createUninstallSession(UninstallParameters parameters) {
    throw UnimplementedError(
      "createUninstallSession() has not been implemented.",
    );
  }

  /// Looks up a previously created uninstall session by [sessionId], returning
  /// its UUID string if found or `null` otherwise.
  Future<String?> getUninstallSession(String sessionId) {
    throw UnimplementedError("getUninstallSession() has not been implemented.");
  }

  /// Returns UUID strings of all persisted uninstall sessions, or only active
  /// sessions when [activeOnly] is `true`.
  Future<List<String>> getUninstallSessions({bool activeOnly = false}) {
    throw UnimplementedError(
      "getUninstallSessions() has not been implemented.",
    );
  }

  /// Whether the uninstall session identified by [sessionId] is currently
  /// active.
  bool isUninstallSessionActive(String sessionId) {
    throw UnimplementedError(
      "isUninstallSessionActive() has not been implemented.",
    );
  }

  /// Whether the uninstall session identified by [sessionId] has completed.
  bool isUninstallSessionCompleted(String sessionId) {
    throw UnimplementedError(
      "isUninstallSessionCompleted() has not been implemented.",
    );
  }

  /// Whether the uninstall session identified by [sessionId] was cancelled.
  bool isUninstallSessionCancelled(String sessionId) {
    throw UnimplementedError(
      "isUninstallSessionCancelled() has not been implemented.",
    );
  }

  /// Launches the uninstall session identified by [sessionId].
  bool launchUninstallSession(String sessionId) {
    throw UnimplementedError(
      "launchUninstallSession() has not been implemented.",
    );
  }

  /// Commits the uninstall session identified by [sessionId].
  bool commitUninstallSession(String sessionId) {
    throw UnimplementedError(
      "commitUninstallSession() has not been implemented.",
    );
  }

  /// Cancels the uninstall session identified by [sessionId].
  void cancelUninstallSession(String sessionId) {
    throw UnimplementedError(
      "cancelUninstallSession() has not been implemented.",
    );
  }

  /// Watches lifecycle state transitions of the uninstall session identified by
  /// [sessionId] passively (without driving `launch`/`commit`).
  Stream<SessionState<UninstallFailure>> watchUninstallSessionState(
    String sessionId,
  ) {
    throw UnimplementedError(
      "watchUninstallSessionState() has not been implemented.",
    );
  }

  /// Drives the lifecycle of the uninstall session identified by [sessionId]
  /// (`launch` / `commit`) until completion and returns its terminal result,
  /// or throws `SessionCancelledException` if cancelled.
  Future<SessionCompletedState<UninstallFailure>> awaitUninstallSession(
    String sessionId,
  ) {
    throw UnimplementedError(
      "awaitUninstallSession() has not been implemented.",
    );
  }
}
