import 'package:flutter/foundation.dart';

import 'ackpine_platform.dart';
import 'models/capabilities.dart';
import 'models/failures.dart';
import 'models/install_parameters.dart';
import 'models/logger.dart';
import 'models/session_state.dart';
import 'models/uninstall_parameters.dart';

/// Consumer-facing entry point for Ackpine's basic flavor on Android.
abstract final class Ackpine {
  /// Default package installer facade.
  static const PackageInstaller packageInstaller = PackageInstaller._();

  /// Default package uninstaller facade.
  static const PackageUninstaller packageUninstaller = PackageUninstaller._();

  /// Deletes Ackpine's notification channel if created.
  static void deleteNotificationChannel() =>
      AckpinePlatform.instance.deleteNotificationChannel();

  /// Enables Ackpine's built-in Android Logcat logger.
  static void enableLogcatLogger() =>
      AckpinePlatform.instance.enableLogcatLogger();

  /// Sets a custom [logger] for Ackpine runtime events, or passes `null` to
  /// disable logging.
  static void setLogger(AckpineLogger? logger) =>
      AckpinePlatform.instance.setLogger(logger);
}

/// Facade for creating and querying single-APK install sessions (Ackpine basic
/// flavor).
@immutable
final class PackageInstaller {
  const new _();

  /// Creates a new install session configured by [parameters].
  InstallSession createSession(InstallParameters parameters) {
    final id = AckpinePlatform.instance.createInstallSession(parameters);
    return InstallSession(id);
  }

  /// Looks up a previously created install session by [sessionId], returning
  /// `null` if no session with that ID exists.
  Future<InstallSession?> getSession(String sessionId) async {
    final id = await AckpinePlatform.instance.getInstallSession(sessionId);
    return id != null ? InstallSession(id) : null;
  }

  /// Returns all persisted install sessions (active and historical).
  Future<List<InstallSession>> getSessions() async {
    final ids = await AckpinePlatform.instance.getInstallSessions();
    return List.unmodifiable(ids.map(InstallSession.new));
  }

  /// Returns all currently active (non-terminal) install sessions.
  Future<List<InstallSession>> getActiveSessions() async {
    final ids = await AckpinePlatform.instance.getInstallSessions(
      activeOnly: true,
    );
    return List.unmodifiable(ids.map(InstallSession.new));
  }

  /// Queries Ackpine's basic-flavor capabilities for [installerType].
  InstallerCapabilities getCapabilities([
    InstallerType installerType = .defaultType,
  ]) => AckpinePlatform.instance.getInstallerCapabilities(installerType);
}

/// Facade for creating and querying package uninstall sessions (Ackpine basic
/// flavor).
@immutable
final class PackageUninstaller {
  const new _();

  /// Creates a new uninstall session configured by [parameters].
  ///
  /// Throws `VersionedUninstallNotSupportedException` if an exact
  /// [UninstallVersion] is requested with [VersionedUninstallPolicy.strict] on
  /// an unsupported Android API level.
  UninstallSession createSession(UninstallParameters parameters) {
    final id = AckpinePlatform.instance.createUninstallSession(parameters);
    return UninstallSession(id);
  }

  /// Looks up a previously created uninstall session by [sessionId], returning
  /// `null` if no session with that ID exists.
  Future<UninstallSession?> getSession(String sessionId) async {
    final id = await AckpinePlatform.instance.getUninstallSession(sessionId);
    return id != null ? UninstallSession(id) : null;
  }

  /// Returns all persisted uninstall sessions (active and historical).
  Future<List<UninstallSession>> getSessions() async {
    final ids = await AckpinePlatform.instance.getUninstallSessions();
    return List.unmodifiable(ids.map(UninstallSession.new));
  }

  /// Returns all currently active (non-terminal) uninstall sessions.
  Future<List<UninstallSession>> getActiveSessions() async {
    final ids = await AckpinePlatform.instance.getUninstallSessions(
      activeOnly: true,
    );
    return List.unmodifiable(ids.map(UninstallSession.new));
  }

  /// Queries Ackpine's basic-flavor capabilities for [uninstallerType].
  UninstallerCapabilities getCapabilities([
    UninstallerType uninstallerType = .defaultType,
  ]) => AckpinePlatform.instance.getUninstallerCapabilities(uninstallerType);
}

/// Base handle for an Ackpine install or uninstall session.
///
/// Session handles are lightweight stateless UUID wrappers — they retain no
/// native JNI references and require no manual disposal.
@immutable
sealed class AckpineSession<F extends AckpineFailure> {
  /// Creates a session handle for [id].
  const new(this.id);

  /// UUID string uniquely identifying this Ackpine session.
  final String id;

  /// Whether this session is currently active.
  bool get isActive;

  /// Whether this session has completed (succeeded or failed).
  bool get isCompleted;

  /// Whether this session was cancelled.
  bool get isCancelled;

  /// Launches session preparation. Returns `true` if the transition succeeded.
  bool launch();

  /// Commits a prepared session. Returns `true` if the transition succeeded.
  bool commit();

  /// Cancels this session.
  void cancel();

  /// Stream of passive lifecycle state updates for this session.
  ///
  /// Observing [states] does not automatically call [launch] or [commit]; use
  /// [awaitResult] for automatic lifecycle driving. The stream closes
  /// automatically once a terminal state is emitted, and cancelling the
  /// subscription disposes the underlying native listener immediately.
  Stream<SessionState<F>> get states;

  /// Automatically drives this session's lifecycle (`launch` / `commit`) via
  /// Ackpine's `TerminalStateListener` until it reaches a terminal state.
  ///
  /// Returns [SessionSucceeded] or [SessionFailed], or throws
  /// `SessionCancelledException` if the session is cancelled.
  Future<SessionCompletedState<F>> awaitResult();
}

/// Handle for a single-APK Ackpine install session with progress reporting.
@immutable
final class InstallSession extends AckpineSession<InstallFailure> {
  /// Creates an [InstallSession] handle for [id].
  ///
  /// Normally obtained from [PackageInstaller.createSession],
  /// [PackageInstaller.getSession], [PackageInstaller.getSessions], or
  /// [PackageInstaller.getActiveSessions].
  const new(super.id);

  @override
  bool get isActive => AckpinePlatform.instance.isInstallSessionActive(id);

  @override
  bool get isCompleted =>
      AckpinePlatform.instance.isInstallSessionCompleted(id);

  @override
  bool get isCancelled =>
      AckpinePlatform.instance.isInstallSessionCancelled(id);

  @override
  bool launch() => AckpinePlatform.instance.launchInstallSession(id);

  @override
  bool commit() => AckpinePlatform.instance.commitInstallSession(id);

  @override
  void cancel() => AckpinePlatform.instance.cancelInstallSession(id);

  @override
  Stream<SessionState<InstallFailure>> get states =>
      AckpinePlatform.instance.watchInstallSessionState(id);

  @override
  Future<SessionCompletedState<InstallFailure>> awaitResult() =>
      AckpinePlatform.instance.awaitInstallSession(id);

  /// Stream of progress snapshots for this install session.
  ///
  /// Closes automatically once the session reaches a terminal state, and
  /// cancelling the subscription disposes the underlying native listener
  /// immediately.
  Stream<SessionProgress> get progress =>
      AckpinePlatform.instance.watchInstallSessionProgress(id);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is InstallSession && id == other.id;

  @override
  int get hashCode => Object.hash(InstallSession, id);

  @override
  String toString() => "InstallSession(id: $id)";
}

/// Handle for an Ackpine package uninstall session.
@immutable
final class UninstallSession extends AckpineSession<UninstallFailure> {
  /// Creates an [UninstallSession] handle for [id].
  ///
  /// Normally obtained from [PackageUninstaller.createSession],
  /// [PackageUninstaller.getSession], [PackageUninstaller.getSessions], or
  /// [PackageUninstaller.getActiveSessions].
  const new(super.id);

  @override
  bool get isActive => AckpinePlatform.instance.isUninstallSessionActive(id);

  @override
  bool get isCompleted =>
      AckpinePlatform.instance.isUninstallSessionCompleted(id);

  @override
  bool get isCancelled =>
      AckpinePlatform.instance.isUninstallSessionCancelled(id);

  @override
  bool launch() => AckpinePlatform.instance.launchUninstallSession(id);

  @override
  bool commit() => AckpinePlatform.instance.commitUninstallSession(id);

  @override
  void cancel() => AckpinePlatform.instance.cancelUninstallSession(id);

  @override
  Stream<SessionState<UninstallFailure>> get states =>
      AckpinePlatform.instance.watchUninstallSessionState(id);

  @override
  Future<SessionCompletedState<UninstallFailure>> awaitResult() =>
      AckpinePlatform.instance.awaitUninstallSession(id);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UninstallSession && id == other.id;

  @override
  int get hashCode => Object.hash(UninstallSession, id);

  @override
  String toString() => "UninstallSession(id: $id)";
}
