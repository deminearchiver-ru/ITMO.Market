import 'dart:async';

import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

import 'ackpine_bindings.g.dart' as bindings;
import 'ackpine_platform.dart';
import 'models/capabilities.dart';
import 'models/confirmation.dart';
import 'models/exceptions.dart';
import 'models/failures.dart';
import 'models/install_parameters.dart';
import 'models/logger.dart';
import 'models/session_state.dart';
import 'models/uninstall_parameters.dart';

/// Android implementation of [AckpinePlatform] backed by Ackpine (`ackpine-core`),
/// Kotlin, JNI, and JNIgen.
class AckpineAndroid extends AckpinePlatform {
  /// Registers this class as the default instance of [AckpinePlatform].
  ///
  /// Called automatically by Flutter's plugin registrant on the root isolate.
  /// Call manually once inside any spawned background isolate before using
  /// `Ackpine`, `PackageInstaller`, or `PackageUninstaller`.
  static void registerWith() {
    AckpinePlatform.instance = AckpineAndroid();
  }

  // --- Global Ackpine API ---

  @override
  void deleteNotificationChannel() {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        bindings.AckpinePlugin.deleteNotificationChannel(context);
      });
    });
  }

  @override
  void enableLogcatLogger() {
    _runJni(bindings.AckpinePlugin.enableLogcatLogger);
  }

  @override
  void setLogger(AckpineLogger? logger) {
    _runJni(() {
      if (logger == null) {
        bindings.AckpinePlugin.logger = null;
        return;
      }
      using((arena) {
        final callback = bindings.AckpineLoggerCallback.implement(
          bindings.$AckpineLoggerCallback(
            onLog: (levelCode, jTag, jMessage, jErrorType, jErrorMessage) {
              final tag = jTag.toDartString(releaseOriginal: true);
              final message = jMessage.toDartString(releaseOriginal: true);
              final errorType = jErrorType?.toDartString(releaseOriginal: true);
              final errorMessage = jErrorMessage?.toDartString(
                releaseOriginal: true,
              );
              logger(
                _decodeLogLevel(levelCode),
                tag,
                message,
                errorType: errorType,
                errorMessage: errorMessage,
              );
            },
            onLog$async: true,
          ),
        )..releasedBy(arena);
        bindings.AckpinePlugin.logger = callback;
      });
    });
  }

  // --- Capabilities API ---

  @override
  InstallerCapabilities getInstallerCapabilities(InstallerType installerType) =>
      _runJni(
        () => using((arena) {
          final raw = bindings.AckpinePlugin.getInstallerCapabilities(
            _encodeInstallerType(installerType),
          )..releasedBy(arena);
          return InstallerCapabilities(
            installerType: _decodeInstallerType(raw[0]),
            skipUserAction: _decodeCapabilityStatus(raw[1]),
            preapproval: _decodeCapabilityStatus(raw[2]),
            constraints: _decodeCapabilityStatus(raw[3]),
            requestUpdateOwnership: _decodeCapabilityStatus(raw[4]),
            packageSource: _decodeCapabilityStatus(raw[5]),
            dontKillApp: _decodeCapabilityStatus(raw[6]),
          );
        }),
      );

  @override
  UninstallerCapabilities getUninstallerCapabilities(
    UninstallerType uninstallerType,
  ) => _runJni(
    () => using((arena) {
      final raw = bindings.AckpinePlugin.getUninstallerCapabilities(
        _encodeUninstallerType(uninstallerType),
      )..releasedBy(arena);
      return UninstallerCapabilities(
        uninstallerType: _decodeUninstallerType(raw[0]),
        uninstallVersion: _decodeCapabilityStatus(raw[1]),
      );
    }),
  );

  // --- PackageInstaller API ---

  @override
  String createInstallSession(InstallParameters parameters) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jApkUri = parameters.apk.toString().toJString()..releasedBy(arena);
      final jNotificationTitle = parameters.notificationData.title?.toJString()
        ?..releasedBy(arena);
      final jNotificationContentText =
          parameters.notificationData.contentText?.toJString()
            ?..releasedBy(arena);
      final jName = parameters.name.toJString()..releasedBy(arena);

      final int installModeCode;
      final JString? jInheritPackageName;
      final bool inheritDontKillApp;
      switch (parameters.installMode) {
        case InstallModeFull():
          installModeCode = 0;
          jInheritPackageName = null;
          inheritDontKillApp = false;
        case InstallModeInheritExisting(:final packageName, :final dontKillApp):
          installModeCode = 1;
          jInheritPackageName = packageName.toJString()..releasedBy(arena);
          inheritDontKillApp = dontKillApp;
      }

      final preapproval = parameters.preapproval;
      final hasPreapproval = preapproval != null;
      final jPreapprovalPackageName = preapproval?.packageName.toJString()
        ?..releasedBy(arena);
      final jPreapprovalLabel = preapproval?.label.toJString()
        ?..releasedBy(arena);
      final jPreapprovalLanguageTag = preapproval?.languageTag.toJString()
        ?..releasedBy(arena);
      final jPreapprovalIconUri = preapproval?.icon?.toString().toJString()
        ?..releasedBy(arena);
      final preapprovalFallback =
          preapproval?.fallbackToOnDemandApproval ?? false;

      final constraints = parameters.constraints;
      final hasConstraints = constraints != .none;
      final int timeoutStrategyCode;
      final int retryCount;
      switch (constraints.timeoutStrategy) {
        case InstallTimeoutStrategyFail():
          timeoutStrategyCode = 0;
          retryCount = 0;
        case InstallTimeoutStrategyCommitEagerly():
          timeoutStrategyCode = 1;
          retryCount = 0;
        case InstallTimeoutStrategyRetry(:final retries):
          timeoutStrategyCode = 2;
          retryCount = retries;
      }

      final jSessionId = bindings.AckpinePlugin.createInstallSession(
        context,
        jApkUri,
        _encodeInstallerType(parameters.installerType),
        _encodeConfirmation(parameters.confirmation),
        jNotificationTitle,
        jNotificationContentText,
        parameters.notificationData.iconResId ?? 0,
        jName,
        parameters.requireUserAction,
        installModeCode,
        jInheritPackageName,
        inheritDontKillApp,
        hasPreapproval,
        jPreapprovalPackageName,
        jPreapprovalLabel,
        jPreapprovalLanguageTag,
        jPreapprovalIconUri,
        preapprovalFallback,
        hasConstraints,
        constraints.timeout.inMilliseconds,
        constraints.isAppNotForegroundRequired,
        constraints.isAppNotInteractingRequired,
        constraints.isAppNotTopVisibleRequired,
        constraints.isDeviceIdleRequired,
        constraints.isNotInCallRequired,
        timeoutStrategyCode,
        retryCount,
        parameters.requestUpdateOwnership,
        _encodePackageSource(parameters.packageSource),
      );
      return jSessionId.toDartString(releaseOriginal: true);
    }),
  );

  @override
  Future<String?> getInstallSession(String sessionId) async {
    final ids = await _invokeSessionIdsAsync((arena, callback) {
      final context = androidApplicationContext..releasedBy(arena);
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      bindings.AckpinePlugin.getInstallSessionAsync(
        context,
        jSessionId,
        callback,
      );
    });
    return ids.isEmpty ? null : ids.first;
  }

  @override
  Future<List<String>> getInstallSessions({bool activeOnly = false}) =>
      _invokeSessionIdsAsync((arena, callback) {
        final context = androidApplicationContext..releasedBy(arena);
        bindings.AckpinePlugin.getInstallSessionsAsync(
          context,
          activeOnly,
          callback,
        );
      });

  @override
  bool isInstallSessionActive(String sessionId) =>
      (_getInstallSessionFlags(sessionId) & _flagActive) != 0;

  @override
  bool isInstallSessionCompleted(String sessionId) =>
      (_getInstallSessionFlags(sessionId) & _flagCompleted) != 0;

  @override
  bool isInstallSessionCancelled(String sessionId) =>
      (_getInstallSessionFlags(sessionId) & _flagCancelled) != 0;

  @override
  bool launchInstallSession(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.launchInstallSession(jSessionId);
    }),
  );

  @override
  bool commitInstallSession(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.commitInstallSession(jSessionId);
    }),
  );

  @override
  void cancelInstallSession(String sessionId) {
    _runJni(() {
      using((arena) {
        final jSessionId = sessionId.toJString()..releasedBy(arena);
        bindings.AckpinePlugin.cancelInstallSession(jSessionId);
      });
    });
  }

  @override
  Stream<SessionState<InstallFailure>> watchInstallSessionState(
    String sessionId,
  ) => _watchState<InstallFailure>(
    sessionId: sessionId,
    addListener: bindings.AckpinePlugin.addInstallStateListener,
    decodeState: _decodeInstallState,
  );

  @override
  Future<SessionCompletedState<InstallFailure>> awaitInstallSession(
    String sessionId,
  ) => _awaitSession<InstallFailure>(
    sessionId: sessionId,
    addListener: bindings.AckpinePlugin.addInstallStateListener,
    decodeState: _decodeInstallState,
  );

  @override
  Stream<SessionProgress> watchInstallSessionProgress(String sessionId) {
    late final StreamController<SessionProgress> controller;
    int? subscriptionId;
    var isDisposed = false;

    void disposeNative() {
      if (isDisposed) return;
      isDisposed = true;
      final id = subscriptionId;
      subscriptionId = null;
      if (id != null) {
        _runJni(() => bindings.AckpinePlugin.disposeSubscription(id));
      }
    }

    controller = StreamController<SessionProgress>(
      onListen: () {
        try {
          subscriptionId = _runJni(
            () => using((arena) {
              final jSessionId = sessionId.toJString()..releasedBy(arena);
              final callback = bindings.AckpineProgressCallback.implement(
                bindings.$AckpineProgressCallback(
                  onProgressChanged: (jId, progress, max) {
                    jId.release();
                    if (controller.isClosed) return;
                    controller.add(
                      SessionProgress(progress: progress, max: max),
                    );
                  },
                  onProgressChanged$async: true,
                  onComplete: (jId) {
                    jId.release();
                    isDisposed = true;
                    subscriptionId = null;
                    if (!controller.isClosed) {
                      unawaited(controller.close());
                    }
                  },
                  onComplete$async: true,
                ),
              )..releasedBy(arena);
              return bindings.AckpinePlugin.addInstallProgressListener(
                jSessionId,
                callback,
              );
            }),
          );
        } on Object catch (e, st) {
          controller.addError(e, st);
          unawaited(controller.close());
        }
      },
      onCancel: disposeNative,
    );
    return controller.stream;
  }

  // --- PackageUninstaller API ---

  @override
  String createUninstallSession(UninstallParameters parameters) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = parameters.packageName.toJString()
        ..releasedBy(arena);
      final jNotificationTitle = parameters.notificationData.title?.toJString()
        ?..releasedBy(arena);
      final jNotificationContentText =
          parameters.notificationData.contentText?.toJString()
            ?..releasedBy(arena);

      final version = parameters.uninstallVersion;
      final jSessionId = bindings.AckpinePlugin.createUninstallSession(
        context,
        jPackageName,
        _encodeUninstallerType(parameters.uninstallerType),
        _encodeConfirmation(parameters.confirmation),
        jNotificationTitle,
        jNotificationContentText,
        parameters.notificationData.iconResId ?? 0,
        version.code ?? -1,
        _encodeVersionedUninstallPolicy(version.policy),
      );
      return jSessionId.toDartString(releaseOriginal: true);
    }),
  );

  @override
  Future<String?> getUninstallSession(String sessionId) async {
    final ids = await _invokeSessionIdsAsync((arena, callback) {
      final context = androidApplicationContext..releasedBy(arena);
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      bindings.AckpinePlugin.getUninstallSessionAsync(
        context,
        jSessionId,
        callback,
      );
    });
    return ids.isEmpty ? null : ids.first;
  }

  @override
  Future<List<String>> getUninstallSessions({bool activeOnly = false}) =>
      _invokeSessionIdsAsync((arena, callback) {
        final context = androidApplicationContext..releasedBy(arena);
        bindings.AckpinePlugin.getUninstallSessionsAsync(
          context,
          activeOnly,
          callback,
        );
      });

  @override
  bool isUninstallSessionActive(String sessionId) =>
      (_getUninstallSessionFlags(sessionId) & _flagActive) != 0;

  @override
  bool isUninstallSessionCompleted(String sessionId) =>
      (_getUninstallSessionFlags(sessionId) & _flagCompleted) != 0;

  @override
  bool isUninstallSessionCancelled(String sessionId) =>
      (_getUninstallSessionFlags(sessionId) & _flagCancelled) != 0;

  @override
  bool launchUninstallSession(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.launchUninstallSession(jSessionId);
    }),
  );

  @override
  bool commitUninstallSession(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.commitUninstallSession(jSessionId);
    }),
  );

  @override
  void cancelUninstallSession(String sessionId) {
    _runJni(() {
      using((arena) {
        final jSessionId = sessionId.toJString()..releasedBy(arena);
        bindings.AckpinePlugin.cancelUninstallSession(jSessionId);
      });
    });
  }

  @override
  Stream<SessionState<UninstallFailure>> watchUninstallSessionState(
    String sessionId,
  ) => _watchState<UninstallFailure>(
    sessionId: sessionId,
    addListener: bindings.AckpinePlugin.addUninstallStateListener,
    decodeState: _decodeUninstallState,
  );

  @override
  Future<SessionCompletedState<UninstallFailure>> awaitUninstallSession(
    String sessionId,
  ) => _awaitSession<UninstallFailure>(
    sessionId: sessionId,
    addListener: bindings.AckpinePlugin.addUninstallStateListener,
    decodeState: _decodeUninstallState,
  );

  // --- Internal JNI helpers ---

  int _getInstallSessionFlags(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.getInstallSessionFlags(jSessionId);
    }),
  );

  int _getUninstallSessionFlags(String sessionId) => _runJni(
    () => using((arena) {
      final jSessionId = sessionId.toJString()..releasedBy(arena);
      return bindings.AckpinePlugin.getUninstallSessionFlags(jSessionId);
    }),
  );

  Future<List<String>> _invokeSessionIdsAsync(
    void Function(Arena arena, bindings.AckpineSessionIdsCallback callback)
    invoke,
  ) {
    final completer = Completer<List<String>>();
    try {
      _runJni(() {
        using((arena) {
          final callback = bindings.AckpineSessionIdsCallback.implement(
            bindings.$AckpineSessionIdsCallback(
              onSuccess: (jIds) {
                final ids = <String>[];
                try {
                  final length = jIds.length;
                  for (var i = 0; i < length; i++) {
                    ids.add(jIds[i].toDartString(releaseOriginal: true));
                  }
                } finally {
                  jIds.release();
                }
                if (!completer.isCompleted) {
                  completer.complete(List.unmodifiable(ids));
                }
              },
              onSuccess$async: true,
              onError: (jErrorType, jMessage) {
                final errorType = jErrorType.toDartString(
                  releaseOriginal: true,
                );
                final message = jMessage?.toDartString(releaseOriginal: true);
                if (!completer.isCompleted) {
                  completer.completeError(
                    AckpineException(
                      message ?? errorType,
                      javaExceptionType: errorType,
                    ),
                  );
                }
              },
              onError$async: true,
            ),
          )..releasedBy(arena);
          invoke(arena, callback);
        });
      });
    } on Object catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
    return completer.future;
  }

  Stream<SessionState<F>> _watchState<F extends AckpineFailure>({
    required String sessionId,
    required int Function(
      JString sessionId,
      bool driveLifecycle,
      bindings.AckpineStateCallback callback,
    )
    addListener,
    required SessionState<F> Function({
      required int stateCode,
      required int failureKind,
      required String? failureMessage,
      required String? failureDetail,
      required String? exceptionType,
    })
    decodeState,
  }) {
    late final StreamController<SessionState<F>> controller;
    int? subscriptionId;
    var isDisposed = false;

    void disposeNative() {
      if (isDisposed) return;
      isDisposed = true;
      final id = subscriptionId;
      subscriptionId = null;
      if (id != null) {
        _runJni(() => bindings.AckpinePlugin.disposeSubscription(id));
      }
    }

    controller = StreamController<SessionState<F>>(
      onListen: () {
        try {
          subscriptionId = _runJni(
            () => using((arena) {
              final jSessionId = sessionId.toJString()..releasedBy(arena);
              final callback = bindings.AckpineStateCallback.implement(
                bindings.$AckpineStateCallback(
                  onStateChanged:
                      (
                        jId,
                        stateCode,
                        failureKind,
                        jFailureMessage,
                        jFailureDetail,
                        jExceptionType,
                      ) {
                        jId.release();
                        final failureMessage = jFailureMessage?.toDartString(
                          releaseOriginal: true,
                        );
                        final failureDetail = jFailureDetail?.toDartString(
                          releaseOriginal: true,
                        );
                        final exceptionType = jExceptionType?.toDartString(
                          releaseOriginal: true,
                        );
                        if (controller.isClosed) return;
                        final state = decodeState(
                          stateCode: stateCode,
                          failureKind: failureKind,
                          failureMessage: failureMessage,
                          failureDetail: failureDetail,
                          exceptionType: exceptionType,
                        );
                        controller.add(state);
                        if (state.isTerminal) {
                          isDisposed = true;
                          subscriptionId = null;
                          unawaited(controller.close());
                        }
                      },
                  onStateChanged$async: true,
                ),
              )..releasedBy(arena);
              return addListener(jSessionId, false, callback);
            }),
          );
        } on Object catch (e, st) {
          controller.addError(e, st);
          unawaited(controller.close());
        }
      },
      onCancel: disposeNative,
    );
    return controller.stream;
  }

  Future<SessionCompletedState<F>> _awaitSession<F extends AckpineFailure>({
    required String sessionId,
    required int Function(
      JString sessionId,
      bool driveLifecycle,
      bindings.AckpineStateCallback callback,
    )
    addListener,
    required SessionState<F> Function({
      required int stateCode,
      required int failureKind,
      required String? failureMessage,
      required String? failureDetail,
      required String? exceptionType,
    })
    decodeState,
  }) {
    final completer = Completer<SessionCompletedState<F>>();
    try {
      _runJni(() {
        using((arena) {
          final jSessionId = sessionId.toJString()..releasedBy(arena);
          final callback = bindings.AckpineStateCallback.implement(
            bindings.$AckpineStateCallback(
              onStateChanged:
                  (
                    jId,
                    stateCode,
                    failureKind,
                    jFailureMessage,
                    jFailureDetail,
                    jExceptionType,
                  ) {
                    final id = jId.toDartString(releaseOriginal: true);
                    final failureMessage = jFailureMessage?.toDartString(
                      releaseOriginal: true,
                    );
                    final failureDetail = jFailureDetail?.toDartString(
                      releaseOriginal: true,
                    );
                    final exceptionType = jExceptionType?.toDartString(
                      releaseOriginal: true,
                    );
                    if (completer.isCompleted) return;
                    final state = decodeState(
                      stateCode: stateCode,
                      failureKind: failureKind,
                      failureMessage: failureMessage,
                      failureDetail: failureDetail,
                      exceptionType: exceptionType,
                    );
                    switch (state) {
                      case SessionCompletedState<F>():
                        completer.complete(state);
                      case SessionCancelled<F>():
                        completer.completeError(SessionCancelledException(id));
                      case SessionPending<F>() ||
                          SessionActive<F>() ||
                          SessionAwaiting<F>() ||
                          SessionCommitted<F>():
                        break;
                    }
                  },
              onStateChanged$async: true,
            ),
          )..releasedBy(arena);
          addListener(jSessionId, true, callback);
        });
      });
    } on Object catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
    return completer.future;
  }

  static R _runJni<R extends Object?>(R Function() action) {
    try {
      return action();
    } on JThrowable catch (e) {
      throw _translateThrowable(e);
    }
  }

  static AckpineException _translateThrowable(JThrowable throwable) {
    final message = throwable.message;
    final stackTrace = throwable.javaStackTrace;
    throwable.release();
    if (stackTrace.contains("VersionedUninstallNotSupportedException")) {
      return VersionedUninstallNotSupportedException(message);
    }
    return AckpineException(message);
  }

  // --- Protocol encoding / decoding ---

  static const _flagActive = 1;
  static const _flagCompleted = 2;
  static const _flagCancelled = 4;

  static AckpineLogLevel _decodeLogLevel(int code) => switch (code) {
    0 => .verbose,
    1 => .debug,
    2 => .info,
    3 => .warn,
    4 => .error,
    _ => .info,
  };

  static int _encodeInstallerType(InstallerType type) => switch (type) {
    .defaultType => 0,
    .intentBased => 1,
    .sessionBased => 2,
  };

  static InstallerType _decodeInstallerType(int code) => switch (code) {
    0 => .defaultType,
    1 => .intentBased,
    2 => .sessionBased,
    _ => throw RangeError.value(code, "installerTypeCode"),
  };

  static int _encodeUninstallerType(UninstallerType type) => switch (type) {
    .defaultType => 0,
    .intentBased => 1,
    .packageInstallerBased => 2,
  };

  static UninstallerType _decodeUninstallerType(int code) => switch (code) {
    0 => .defaultType,
    1 => .intentBased,
    2 => .packageInstallerBased,
    _ => throw RangeError.value(code, "uninstallerTypeCode"),
  };

  static CapabilityStatus _decodeCapabilityStatus(int code) => switch (code) {
    0 => .supported,
    1 => .unsupported,
    2 => .unreliable,
    _ => throw RangeError.value(code, "capabilityStatusCode"),
  };

  static int _encodeConfirmation(Confirmation confirmation) =>
      switch (confirmation) {
        .deferred => 0,
        .immediate => 1,
      };

  static int _encodePackageSource(PackageSource source) => switch (source) {
    .unspecified => 0,
    .other => 1,
    .store => 2,
    .localFile => 3,
    .downloadedFile => 4,
  };

  static int _encodeVersionedUninstallPolicy(VersionedUninstallPolicy policy) =>
      switch (policy) {
        .strict => 0,
        .allowNameOnly => 1,
      };

  static SessionState<InstallFailure> _decodeInstallState({
    required int stateCode,
    required int failureKind,
    required String? failureMessage,
    required String? failureDetail,
    required String? exceptionType,
  }) => switch (stateCode) {
    0 => const SessionPending<InstallFailure>(),
    1 => const SessionActive<InstallFailure>(),
    2 => const SessionAwaiting<InstallFailure>(),
    3 => const SessionCommitted<InstallFailure>(),
    4 => const SessionCancelled<InstallFailure>(),
    5 => const SessionSucceeded<InstallFailure>(),
    6 => SessionFailed<InstallFailure>(
      _decodeInstallFailure(
        failureKind: failureKind,
        message: failureMessage,
        detail: failureDetail,
        exceptionType: exceptionType,
      ),
    ),
    _ => throw RangeError.value(stateCode, "stateCode"),
  };

  static InstallFailure _decodeInstallFailure({
    required int failureKind,
    required String? message,
    required String? detail,
    required String? exceptionType,
  }) => switch (failureKind) {
    0 => InstallFailure.generic(message: message),
    1 => InstallFailure.aborted(message: message),
    2 => InstallFailure.blocked(message: message, otherPackageName: detail),
    3 => InstallFailure.conflict(message: message, otherPackageName: detail),
    4 => InstallFailure.exceptional(
      exceptionType: exceptionType ?? "java.lang.Exception",
      message: message,
    ),
    5 => InstallFailure.incompatible(message: message),
    6 => InstallFailure.invalid(message: message),
    7 => InstallFailure.storage(message: message, storagePath: detail),
    8 => InstallFailure.timeout(message: message),
    _ => InstallFailure.generic(message: message),
  };

  static SessionState<UninstallFailure> _decodeUninstallState({
    required int stateCode,
    required int failureKind,
    required String? failureMessage,
    required String? failureDetail,
    required String? exceptionType,
  }) => switch (stateCode) {
    0 => const SessionPending<UninstallFailure>(),
    1 => const SessionActive<UninstallFailure>(),
    2 => const SessionAwaiting<UninstallFailure>(),
    3 => const SessionCommitted<UninstallFailure>(),
    4 => const SessionCancelled<UninstallFailure>(),
    5 => const SessionSucceeded<UninstallFailure>(),
    6 => SessionFailed<UninstallFailure>(
      _decodeUninstallFailure(
        failureKind: failureKind,
        message: failureMessage,
        detail: failureDetail,
        exceptionType: exceptionType,
      ),
    ),
    _ => throw RangeError.value(stateCode, "stateCode"),
  };

  static UninstallFailure _decodeUninstallFailure({
    required int failureKind,
    required String? message,
    required String? detail,
    required String? exceptionType,
  }) => switch (failureKind) {
    0 => UninstallFailure.generic(message: message),
    1 => UninstallFailure.aborted(message: message),
    2 => UninstallFailure.blocked(message: message, otherPackageName: detail),
    3 => UninstallFailure.conflict(message: message, otherPackageName: detail),
    4 => UninstallFailure.exceptional(
      exceptionType: exceptionType ?? "java.lang.Exception",
      message: message,
    ),
    5 => UninstallFailure.unsupported(message: message),
    _ => UninstallFailure.generic(message: message),
  };
}
