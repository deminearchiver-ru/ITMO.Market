import 'dart:async';

import 'package:ackpine_android/ackpine_android.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _InvalidAckpinePlatform implements AckpinePlatform {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAckpinePlatform extends AckpinePlatform
    with MockPlatformInterfaceMixin {
  int deleteNotificationChannelCalls = 0;
  int enableLogcatLoggerCalls = 0;
  final List<AckpineLogger?> registeredLoggers = <AckpineLogger?>[];

  InstallerType? lastCapabilitiesInstallerType;
  UninstallerType? lastCapabilitiesUninstallerType;
  InstallerCapabilities installerCapabilities = const InstallerCapabilities(
    installerType: .sessionBased,
    skipUserAction: .supported,
    preapproval: .supported,
    constraints: .supported,
    requestUpdateOwnership: .supported,
    packageSource: .supported,
    dontKillApp: .unreliable,
  );
  UninstallerCapabilities uninstallerCapabilities =
      const UninstallerCapabilities(
        uninstallerType: .packageInstallerBased,
        uninstallVersion: .supported,
      );

  InstallParameters? lastInstallParameters;
  UninstallParameters? lastUninstallParameters;
  bool throwVersionedUninstallUnsupported = false;

  final Map<String, bool> activeFlags = <String, bool>{};
  final Map<String, bool> completedFlags = <String, bool>{};
  final Map<String, bool> cancelledFlags = <String, bool>{};
  final List<String> launchedIds = <String>[];
  final List<String> committedIds = <String>[];
  final List<String> cancelledIds = <String>[];

  final List<String> persistedInstallIds = <String>[];
  final List<String> activeInstallIds = <String>[];
  final List<String> persistedUninstallIds = <String>[];
  final List<String> activeUninstallIds = <String>[];

  StreamController<SessionState<InstallFailure>>? installStateController;
  StreamController<SessionProgress>? installProgressController;
  StreamController<SessionState<UninstallFailure>>? uninstallStateController;
  int stateStreamCancelCount = 0;
  int progressStreamCancelCount = 0;

  Future<SessionCompletedState<InstallFailure>>? nextInstallAwaitResult;
  Future<SessionCompletedState<UninstallFailure>>? nextUninstallAwaitResult;

  int _nextId = 1;

  @override
  void deleteNotificationChannel() {
    deleteNotificationChannelCalls++;
  }

  @override
  void enableLogcatLogger() {
    enableLogcatLoggerCalls++;
  }

  @override
  void setLogger(AckpineLogger? logger) {
    registeredLoggers.add(logger);
  }

  @override
  InstallerCapabilities getInstallerCapabilities(InstallerType installerType) {
    lastCapabilitiesInstallerType = installerType;
    return installerCapabilities;
  }

  @override
  UninstallerCapabilities getUninstallerCapabilities(
    UninstallerType uninstallerType,
  ) {
    lastCapabilitiesUninstallerType = uninstallerType;
    return uninstallerCapabilities;
  }

  @override
  String createInstallSession(InstallParameters parameters) {
    lastInstallParameters = parameters;
    final id = "install-${_nextId++}";
    persistedInstallIds.add(id);
    activeInstallIds.add(id);
    activeFlags[id] = true;
    return id;
  }

  @override
  Future<String?> getInstallSession(String sessionId) async =>
      persistedInstallIds.contains(sessionId) ? sessionId : null;

  @override
  Future<List<String>> getInstallSessions({bool activeOnly = false}) async =>
      List.unmodifiable(activeOnly ? activeInstallIds : persistedInstallIds);

  @override
  bool isInstallSessionActive(String sessionId) =>
      activeFlags[sessionId] ?? false;

  @override
  bool isInstallSessionCompleted(String sessionId) =>
      completedFlags[sessionId] ?? false;

  @override
  bool isInstallSessionCancelled(String sessionId) =>
      cancelledFlags[sessionId] ?? false;

  @override
  bool launchInstallSession(String sessionId) {
    launchedIds.add(sessionId);
    return true;
  }

  @override
  bool commitInstallSession(String sessionId) {
    committedIds.add(sessionId);
    return true;
  }

  @override
  void cancelInstallSession(String sessionId) {
    cancelledIds.add(sessionId);
    cancelledFlags[sessionId] = true;
    activeFlags[sessionId] = false;
  }

  @override
  Stream<SessionState<InstallFailure>> watchInstallSessionState(
    String sessionId,
  ) {
    final controller = StreamController<SessionState<InstallFailure>>(
      onCancel: () {
        stateStreamCancelCount++;
      },
    );
    installStateController = controller;
    return controller.stream;
  }

  @override
  Future<SessionCompletedState<InstallFailure>> awaitInstallSession(
    String sessionId,
  ) =>
      nextInstallAwaitResult ??
      Future.value(const SessionSucceeded<InstallFailure>());

  @override
  Stream<SessionProgress> watchInstallSessionProgress(String sessionId) {
    final controller = StreamController<SessionProgress>(
      onCancel: () {
        progressStreamCancelCount++;
      },
    );
    installProgressController = controller;
    return controller.stream;
  }

  @override
  String createUninstallSession(UninstallParameters parameters) {
    lastUninstallParameters = parameters;
    if (throwVersionedUninstallUnsupported) {
      throw const VersionedUninstallNotSupportedException(
        "Version 42 cannot be targeted on Android API level 25",
      );
    }
    final id = "uninstall-${_nextId++}";
    persistedUninstallIds.add(id);
    activeUninstallIds.add(id);
    activeFlags[id] = true;
    return id;
  }

  @override
  Future<String?> getUninstallSession(String sessionId) async =>
      persistedUninstallIds.contains(sessionId) ? sessionId : null;

  @override
  Future<List<String>> getUninstallSessions({bool activeOnly = false}) async =>
      List.unmodifiable(
        activeOnly ? activeUninstallIds : persistedUninstallIds,
      );

  @override
  bool isUninstallSessionActive(String sessionId) =>
      activeFlags[sessionId] ?? false;

  @override
  bool isUninstallSessionCompleted(String sessionId) =>
      completedFlags[sessionId] ?? false;

  @override
  bool isUninstallSessionCancelled(String sessionId) =>
      cancelledFlags[sessionId] ?? false;

  @override
  bool launchUninstallSession(String sessionId) {
    launchedIds.add(sessionId);
    return true;
  }

  @override
  bool commitUninstallSession(String sessionId) {
    committedIds.add(sessionId);
    return true;
  }

  @override
  void cancelUninstallSession(String sessionId) {
    cancelledIds.add(sessionId);
    cancelledFlags[sessionId] = true;
    activeFlags[sessionId] = false;
  }

  @override
  Stream<SessionState<UninstallFailure>> watchUninstallSessionState(
    String sessionId,
  ) {
    final controller = StreamController<SessionState<UninstallFailure>>(
      onCancel: () {
        stateStreamCancelCount++;
      },
    );
    uninstallStateController = controller;
    return controller.stream;
  }

  @override
  Future<SessionCompletedState<UninstallFailure>> awaitUninstallSession(
    String sessionId,
  ) =>
      nextUninstallAwaitResult ??
      Future.value(const SessionSucceeded<UninstallFailure>());
}

void main() {
  final initialPlatform = AckpinePlatform.instance;

  tearDown(() {
    AckpinePlatform.instance = initialPlatform;
  });

  group("AckpinePlatform & AckpineDefault", () {
    test("defaults to AckpineDefault", () {
      expect(AckpinePlatform.instance, isA<AckpineDefault>());
    });

    test("every AckpineDefault method throws UnimplementedError", () {
      final platform = AckpineDefault();
      final installParams = InstallParameters(apk: Uri.file("/tmp/app.apk"));
      const uninstallParams = UninstallParameters(
        packageName: "com.example.app",
      );

      expect(platform.deleteNotificationChannel, throwsUnimplementedError);
      expect(platform.enableLogcatLogger, throwsUnimplementedError);
      expect(() => platform.setLogger(null), throwsUnimplementedError);
      expect(
        () => platform.getInstallerCapabilities(.defaultType),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getUninstallerCapabilities(.defaultType),
        throwsUnimplementedError,
      );
      expect(
        () => platform.createInstallSession(installParams),
        throwsUnimplementedError,
      );
      expect(() => platform.getInstallSession("id"), throwsUnimplementedError);
      expect(platform.getInstallSessions, throwsUnimplementedError);
      expect(
        () => platform.isInstallSessionActive("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.isInstallSessionCompleted("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.isInstallSessionCancelled("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.launchInstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.commitInstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.cancelInstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.watchInstallSessionState("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.awaitInstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.watchInstallSessionProgress("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.createUninstallSession(uninstallParams),
        throwsUnimplementedError,
      );
      expect(
        () => platform.getUninstallSession("id"),
        throwsUnimplementedError,
      );
      expect(platform.getUninstallSessions, throwsUnimplementedError);
      expect(
        () => platform.isUninstallSessionActive("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.isUninstallSessionCompleted("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.isUninstallSessionCancelled("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.launchUninstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.commitUninstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.cancelUninstallSession("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.watchUninstallSessionState("id"),
        throwsUnimplementedError,
      );
      expect(
        () => platform.awaitUninstallSession("id"),
        throwsUnimplementedError,
      );
    });

    test("verifies PlatformInterface token", () {
      expect(
        () => AckpinePlatform.instance = _InvalidAckpinePlatform(),
        throwsA(isA<AssertionError>()),
      );

      final fake = _FakeAckpinePlatform();
      AckpinePlatform.instance = fake;
      expect(AckpinePlatform.instance, same(fake));
    });
  });

  group("Ackpine global API & capabilities", () {
    late _FakeAckpinePlatform fake;

    setUp(() {
      fake = _FakeAckpinePlatform();
      AckpinePlatform.instance = fake;
    });

    test("delegates notification channel and logger methods", () {
      void logger(
        AckpineLogLevel level,
        String tag,
        String message, {
        String? errorType,
        String? errorMessage,
      }) {}

      Ackpine.deleteNotificationChannel();
      Ackpine.enableLogcatLogger();
      Ackpine.setLogger(logger);
      Ackpine.setLogger(null);

      expect(fake.deleteNotificationChannelCalls, 1);
      expect(fake.enableLogcatLoggerCalls, 1);
      expect(fake.registeredLoggers, [logger, null]);
    });

    test("queries installer and uninstaller capabilities", () {
      final installerCaps = Ackpine.packageInstaller.getCapabilities();
      expect(fake.lastCapabilitiesInstallerType, InstallerType.defaultType);
      expect(installerCaps.installerType, InstallerType.sessionBased);
      expect(installerCaps.skipUserAction.isSupported, isTrue);
      expect(installerCaps.skipUserAction.isAvailable, isTrue);
      expect(installerCaps.skipUserAction.isUnavailable, isFalse);
      expect(installerCaps.dontKillApp.isSupported, isFalse);
      expect(installerCaps.dontKillApp.isAvailable, isTrue);
      expect(installerCaps.dontKillApp.isUnavailable, isFalse);
      expect(CapabilityStatus.unsupported.isUnavailable, isTrue);
      expect(CapabilityStatus.unsupported.isAvailable, isFalse);

      final uninstallerCaps = Ackpine.packageUninstaller.getCapabilities(
        .packageInstallerBased,
      );
      expect(
        fake.lastCapabilitiesUninstallerType,
        UninstallerType.packageInstallerBased,
      );
      expect(
        uninstallerCaps.uninstallerType,
        UninstallerType.packageInstallerBased,
      );
      expect(uninstallerCaps.uninstallVersion, CapabilityStatus.supported);
    });
  });

  group("PackageInstaller & InstallSession", () {
    late _FakeAckpinePlatform fake;

    setUp(() {
      fake = _FakeAckpinePlatform();
      AckpinePlatform.instance = fake;
    });

    test("uses exact Ackpine 0.27.0 parameter defaults and Dart Uri", () {
      final apkUri = Uri.parse("content://ru.itmo.market/apks/sample.apk");
      final params = InstallParameters(apk: apkUri);

      expect(params.apk, apkUri);
      expect(params.installerType, InstallerType.defaultType);
      expect(params.confirmation, Confirmation.deferred);
      expect(params.notificationData, NotificationData.defaultData);
      expect(params.name, "");
      expect(params.requireUserAction, isTrue);
      expect(params.installMode, const InstallMode.full());
      expect(params.preapproval, isNull);
      expect(params.constraints, InstallConstraints.none);
      expect(params.requestUpdateOwnership, isFalse);
      expect(params.packageSource, PackageSource.unspecified);

      const gentle = InstallConstraints.gentleUpdate(
        timeout: Duration(seconds: 30),
        timeoutStrategy: .retry(2),
      );
      expect(gentle.isAppNotInteractingRequired, isTrue);
      expect(gentle.isAppNotForegroundRequired, isFalse);
      expect(gentle.timeout, const Duration(seconds: 30));
      expect(gentle.timeoutStrategy, const InstallTimeoutStrategy.retry(2));
    });

    test("creates, queries, controls, and compares install sessions", () async {
      final apkUri = Uri.file("/data/user/0/app/cache/demo.apk");
      final iconUri = Uri.parse("content://ru.itmo.market/icons/demo.png");
      final params = InstallParameters(
        apk: apkUri,
        installerType: .sessionBased,
        confirmation: .immediate,
        notificationData: const NotificationData(
          title: "Install Demo",
          contentText: "Tap to confirm",
          iconResId: 123,
        ),
        name: "demo.apk",
        requireUserAction: false,
        installMode: const .inheritExisting(
          packageName: "com.example.demo",
          dontKillApp: true,
        ),
        preapproval: InstallPreapproval(
          packageName: "com.example.demo",
          label: "Demo",
          languageTag: "en-US",
          icon: iconUri,
          fallbackToOnDemandApproval: true,
        ),
        constraints: const .gentleUpdate(
          timeout: Duration(minutes: 1),
          timeoutStrategy: .commitEagerly(),
        ),
        requestUpdateOwnership: true,
        packageSource: .store,
      );

      final session = Ackpine.packageInstaller.createSession(params);
      expect(fake.lastInstallParameters, params);
      expect(session, InstallSession(session.id));
      expect(session.hashCode, InstallSession(session.id).hashCode);

      expect(await Ackpine.packageInstaller.getSession(session.id), session);
      expect(await Ackpine.packageInstaller.getSession("missing"), isNull);
      expect(await Ackpine.packageInstaller.getSessions(), [session]);
      expect(await Ackpine.packageInstaller.getActiveSessions(), [session]);

      expect(session.isActive, isTrue);
      expect(session.isCompleted, isFalse);
      expect(session.isCancelled, isFalse);
      expect(session.launch(), isTrue);
      expect(session.commit(), isTrue);
      session.cancel();
      expect(session.isCancelled, isTrue);
      expect(fake.launchedIds, [session.id]);
      expect(fake.committedIds, [session.id]);
      expect(fake.cancelledIds, [session.id]);
    });

    test(
      "streams install states and progress and disposes on cancel",
      () async {
        final session = Ackpine.packageInstaller.createSession(
          InstallParameters(apk: Uri.file("/tmp/a.apk")),
        );

        final states = <SessionState<InstallFailure>>[];
        final stateSub = session.states.listen(states.add);
        fake.installStateController!
          ..add(const SessionPending())
          ..add(const SessionActive())
          ..add(const SessionAwaiting());
        await Future<void>.delayed(Duration.zero);
        await stateSub.cancel();
        expect(fake.stateStreamCancelCount, 1);
        expect(states, const [
          SessionPending<InstallFailure>(),
          SessionActive<InstallFailure>(),
          SessionAwaiting<InstallFailure>(),
        ]);

        final progresses = <SessionProgress>[];
        final progressSub = session.progress.listen(progresses.add);
        fake.installProgressController!
          ..add(const SessionProgress(progress: 25))
          ..add(const SessionProgress(progress: 100));
        await Future<void>.delayed(Duration.zero);
        await progressSub.cancel();
        expect(fake.progressStreamCancelCount, 1);
        expect(progresses.first.fraction, 0.25);
        expect(progresses.last.fraction, 1.0);
        expect(const SessionProgress(progress: 5, max: 0).fraction, 0.0);
      },
    );

    test(
      "awaitResult returns succeeded, failed, or throws cancelled",
      () async {
        final session = Ackpine.packageInstaller.createSession(
          InstallParameters(apk: Uri.file("/tmp/a.apk")),
        );

        fake.nextInstallAwaitResult = Future.value(
          const SessionSucceeded<InstallFailure>(),
        );
        expect(
          await session.awaitResult(),
          const SessionSucceeded<InstallFailure>(),
        );

        const failure = InstallFailure.storage(
          message: "No space",
          storagePath: "/data",
        );
        fake.nextInstallAwaitResult = Future.value(
          const SessionFailed<InstallFailure>(failure),
        );
        expect(
          await session.awaitResult(),
          const SessionFailed<InstallFailure>(failure),
        );

        fake.nextInstallAwaitResult = Future.error(
          SessionCancelledException(session.id),
        );
        await expectLater(
          session.awaitResult(),
          throwsA(isA<SessionCancelledException>()),
        );
      },
    );
  });

  group("PackageUninstaller & UninstallSession", () {
    late _FakeAckpinePlatform fake;

    setUp(() {
      fake = _FakeAckpinePlatform();
      AckpinePlatform.instance = fake;
    });

    test("uses exact defaults and supports exact UninstallVersion", () async {
      const defaults = UninstallParameters(packageName: "com.example.a");
      expect(defaults.uninstallerType, UninstallerType.defaultType);
      expect(defaults.confirmation, Confirmation.deferred);
      expect(defaults.notificationData, NotificationData.defaultData);
      expect(defaults.uninstallVersion, UninstallVersion.highest);
      expect(defaults.uninstallVersion.isHighest, isTrue);

      const versioned = UninstallParameters(
        packageName: "com.example.b",
        uninstallerType: .packageInstallerBased,
        confirmation: .immediate,
        uninstallVersion: UninstallVersion(42, policy: .allowNameOnly),
      );
      final session = Ackpine.packageUninstaller.createSession(versioned);
      expect(fake.lastUninstallParameters, versioned);
      expect(versioned.uninstallVersion.isHighest, isFalse);
      expect(versioned.uninstallVersion.code, 42);
      expect(await Ackpine.packageUninstaller.getSession(session.id), session);
      expect(await Ackpine.packageUninstaller.getSessions(), [session]);
      expect(await Ackpine.packageUninstaller.getActiveSessions(), [session]);

      expect(session.launch(), isTrue);
      expect(session.commit(), isTrue);
      session.cancel();
      expect(session.isCancelled, isTrue);
    });

    test("propagates VersionedUninstallNotSupportedException", () {
      fake.throwVersionedUninstallUnsupported = true;
      expect(
        () => Ackpine.packageUninstaller.createSession(
          const UninstallParameters(
            packageName: "com.example.b",
            uninstallVersion: UninstallVersion(42),
          ),
        ),
        throwsA(isA<VersionedUninstallNotSupportedException>()),
      );
    });

    test("streams uninstall states and awaits terminal outcome", () async {
      final session = Ackpine.packageUninstaller.createSession(
        const UninstallParameters(packageName: "com.example.c"),
      );

      final statesFuture = session.states.toList();
      fake.uninstallStateController!
        ..add(const SessionPending())
        ..add(const SessionCommitted())
        ..add(const SessionSucceeded());
      await fake.uninstallStateController!.close();
      expect(await statesFuture, const [
        SessionPending<UninstallFailure>(),
        SessionCommitted<UninstallFailure>(),
        SessionSucceeded<UninstallFailure>(),
      ]);

      const failure = UninstallFailure.blocked(
        message: "Blocked",
        otherPackageName: "com.admin.policy",
      );
      fake.nextUninstallAwaitResult = Future.value(
        const SessionFailed<UninstallFailure>(failure),
      );
      expect(
        await session.awaitResult(),
        const SessionFailed<UninstallFailure>(failure),
      );
    });
  });

  group("Exhaustive sealed pattern matching", () {
    test("matches every SessionState, InstallFailure, UninstallFailure, "
        "InstallMode, and InstallTimeoutStrategy subtype", () {
      String describeState(SessionState<InstallFailure> state) =>
          switch (state) {
            SessionPending() => "pending",
            SessionActive() => "active",
            SessionAwaiting() => "awaiting",
            SessionCommitted() => "committed",
            SessionCancelled() => "cancelled",
            SessionSucceeded() => "succeeded",
            SessionFailed(:final failure) =>
              "failed:${describeInstall(failure)}",
          };

      expect(
        const [
          SessionPending<InstallFailure>(),
          SessionActive<InstallFailure>(),
          SessionAwaiting<InstallFailure>(),
          SessionCommitted<InstallFailure>(),
          SessionCancelled<InstallFailure>(),
          SessionSucceeded<InstallFailure>(),
          SessionFailed<InstallFailure>(InstallFailure.generic(message: "g")),
        ].map(describeState).toList(),
        [
          "pending",
          "active",
          "awaiting",
          "committed",
          "cancelled",
          "succeeded",
          "failed:generic:g",
        ],
      );

      expect(const SessionPending<InstallFailure>().isTerminal, isFalse);
      expect(const SessionCancelled<InstallFailure>().isTerminal, isTrue);
      expect(const SessionCancelled<InstallFailure>().isCompleted, isFalse);
      expect(const SessionSucceeded<InstallFailure>().isCompleted, isTrue);

      const allInstallFailures = <InstallFailure>[
        InstallFailure.generic(message: "g"),
        InstallFailure.aborted(message: "a"),
        InstallFailure.blocked(message: "b", otherPackageName: "p1"),
        InstallFailure.conflict(message: "c", otherPackageName: "p2"),
        InstallFailure.exceptional(exceptionType: "IOException", message: "e"),
        InstallFailure.incompatible(message: "inc"),
        InstallFailure.invalid(message: "inv"),
        InstallFailure.storage(message: "s", storagePath: "/data"),
        InstallFailure.timeout(message: "t"),
      ];
      expect(allInstallFailures.map(describeInstall).toList(), [
        "generic:g",
        "aborted:a",
        "blocked:p1",
        "conflict:p2",
        "exceptional:IOException",
        "incompatible:inc",
        "invalid:inv",
        "storage:/data",
        "timeout:t",
      ]);

      const allUninstallFailures = <UninstallFailure>[
        UninstallFailure.generic(message: "g"),
        UninstallFailure.aborted(message: "a"),
        UninstallFailure.blocked(message: "b", otherPackageName: "p1"),
        UninstallFailure.conflict(message: "c", otherPackageName: "p2"),
        UninstallFailure.exceptional(
          exceptionType: "SecurityException",
          message: "e",
        ),
        UninstallFailure.unsupported(message: "u"),
      ];
      expect(allUninstallFailures.map(describeUninstall).toList(), [
        "generic:g",
        "aborted:a",
        "blocked:p1",
        "conflict:p2",
        "exceptional:SecurityException",
        "unsupported:u",
      ]);

      const modes = <InstallMode>[
        InstallMode.full(),
        InstallMode.inheritExisting(packageName: "com.app", dontKillApp: true),
      ];
      expect(
        modes
            .map(
              (m) => switch (m) {
                InstallModeFull() => "full",
                InstallModeInheritExisting(
                  :final packageName,
                  :final dontKillApp,
                ) =>
                  "inherit:$packageName:$dontKillApp",
              },
            )
            .toList(),
        ["full", "inherit:com.app:true"],
      );

      const strategies = <InstallTimeoutStrategy>[
        InstallTimeoutStrategy.fail(),
        InstallTimeoutStrategy.commitEagerly(),
        InstallTimeoutStrategy.retry(3),
      ];
      expect(
        strategies
            .map(
              (s) => switch (s) {
                InstallTimeoutStrategyFail() => "fail",
                InstallTimeoutStrategyCommitEagerly() => "eager",
                InstallTimeoutStrategyRetry(:final retries) => "retry:$retries",
              },
            )
            .toList(),
        ["fail", "eager", "retry:3"],
      );
    });
  });
}

String describeInstall(InstallFailure failure) => switch (failure) {
  InstallFailureGeneric(:final message) => "generic:$message",
  InstallFailureAborted(:final message) => "aborted:$message",
  InstallFailureBlocked(:final otherPackageName) => "blocked:$otherPackageName",
  InstallFailureConflict(:final otherPackageName) =>
    "conflict:$otherPackageName",
  InstallFailureExceptional(:final exceptionType) =>
    "exceptional:$exceptionType",
  InstallFailureIncompatible(:final message) => "incompatible:$message",
  InstallFailureInvalid(:final message) => "invalid:$message",
  InstallFailureStorage(:final storagePath) => "storage:$storagePath",
  InstallFailureTimeout(:final message) => "timeout:$message",
};

String describeUninstall(UninstallFailure failure) => switch (failure) {
  UninstallFailureGeneric(:final message) => "generic:$message",
  UninstallFailureAborted(:final message) => "aborted:$message",
  UninstallFailureBlocked(:final otherPackageName) =>
    "blocked:$otherPackageName",
  UninstallFailureConflict(:final otherPackageName) =>
    "conflict:$otherPackageName",
  UninstallFailureExceptional(:final exceptionType) =>
    "exceptional:$exceptionType",
  UninstallFailureUnsupported(:final message) => "unsupported:$message",
};
