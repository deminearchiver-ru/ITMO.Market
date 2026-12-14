import 'package:flutter/foundation.dart';

import 'confirmation.dart';

/// Android package installer implementation backend.
enum InstallerType {
  /// Ackpine's recommended default (`sessionBased` on API 21+, `intentBased`
  /// on older versions).
  defaultType,

  /// Legacy `ACTION_INSTALL_PACKAGE` intent-based installer.
  intentBased,

  /// Android `PackageInstaller` session-based installer.
  sessionBased,
}

/// Hint indicating where the APK being installed came from (API 33+ with
/// [InstallerType.sessionBased]).
enum PackageSource {
  /// Package source is not specified.
  unspecified,

  /// Package originated from an unspecified third-party source.
  other,

  /// Package originated from an app store.
  store,

  /// Package originated from a local file on the device.
  localFile,

  /// Package originated from a downloaded file.
  downloadedFile,
}

/// Mode for an install session.
@immutable
sealed class InstallMode {
  const new();

  /// Full replacement install mode (default).
  const factory full() = InstallModeFull;

  /// Inherit existing installed splits/files for [packageName].
  const factory inheritExisting({
    required String packageName,
    bool dontKillApp,
  }) = InstallModeInheritExisting;
}

/// Full install mode replacing all existing APK artifacts.
@immutable
final class InstallModeFull extends InstallMode {
  /// Creates an [InstallModeFull].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is InstallModeFull;

  @override
  int get hashCode => (InstallModeFull).hashCode;

  @override
  String toString() => "InstallMode.full()";
}

/// Inherit-existing install mode keeping unchanged artifacts from an existing
/// installation of [packageName].
@immutable
final class InstallModeInheritExisting extends InstallMode {
  /// Creates an [InstallModeInheritExisting].
  const new({required this.packageName, this.dontKillApp = false});

  /// Package name of the existing installation to inherit from.
  final String packageName;

  /// Whether to avoid killing the running app process when supported (API 34+).
  final bool dontKillApp;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallModeInheritExisting &&
          packageName == other.packageName &&
          dontKillApp == other.dontKillApp;

  @override
  int get hashCode => Object.hash(packageName, dontKillApp);

  @override
  String toString() =>
      "InstallMode.inheritExisting("
      "packageName: $packageName, "
      "dontKillApp: $dontKillApp"
      ")";
}

/// Details for requesting pre-commit install approval on Android 14+ (API 34+)
/// with [InstallerType.sessionBased].
@immutable
final class InstallPreapproval {
  /// Creates an [InstallPreapproval].
  const new({
    required this.packageName,
    required this.label,
    required this.languageTag,
    this.icon,
    this.fallbackToOnDemandApproval = false,
  });

  /// Package name of the app to be installed.
  final String packageName;

  /// User-visible label of the app to be installed.
  final String label;

  /// IETF BCP 47 language tag for [label] (for example, `"en-US"`).
  final String languageTag;

  /// Optional URI of the app icon (`content://` or `file://`).
  final Uri? icon;

  /// Whether to fall back to standard on-demand user approval if preapproval
  /// is unavailable.
  final bool fallbackToOnDemandApproval;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallPreapproval &&
          packageName == other.packageName &&
          label == other.label &&
          languageTag == other.languageTag &&
          icon == other.icon &&
          fallbackToOnDemandApproval == other.fallbackToOnDemandApproval;

  @override
  int get hashCode => Object.hash(
    packageName,
    label,
    languageTag,
    icon,
    fallbackToOnDemandApproval,
  );

  @override
  String toString() =>
      "InstallPreapproval("
      "packageName: $packageName, "
      "label: $label, "
      "languageTag: $languageTag, "
      "icon: $icon, "
      "fallbackToOnDemandApproval: $fallbackToOnDemandApproval"
      ")";
}

/// Strategy for handling a timeout when [InstallConstraints] are not satisfied.
@immutable
sealed class InstallTimeoutStrategy {
  const new();

  /// Report an `InstallFailureTimeout` failure when the timeout expires.
  const factory fail() = InstallTimeoutStrategyFail;

  /// Commit the session immediately after timeout even if constraints are not
  /// satisfied.
  const factory commitEagerly() = InstallTimeoutStrategyCommitEagerly;

  /// Retry waiting for constraints up to [retries] times (`retries > 0`).
  const factory retry(int retries) = InstallTimeoutStrategyRetry;
}

/// Fail when install constraints time out.
@immutable
final class InstallTimeoutStrategyFail extends InstallTimeoutStrategy {
  /// Creates an [InstallTimeoutStrategyFail].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is InstallTimeoutStrategyFail;

  @override
  int get hashCode => (InstallTimeoutStrategyFail).hashCode;

  @override
  String toString() => "InstallTimeoutStrategy.fail()";
}

/// Commit eagerly when install constraints time out.
@immutable
final class InstallTimeoutStrategyCommitEagerly extends InstallTimeoutStrategy {
  /// Creates an [InstallTimeoutStrategyCommitEagerly].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is InstallTimeoutStrategyCommitEagerly;

  @override
  int get hashCode => (InstallTimeoutStrategyCommitEagerly).hashCode;

  @override
  String toString() => "InstallTimeoutStrategy.commitEagerly()";
}

/// Retry waiting for install constraints up to [retries] times.
@immutable
final class InstallTimeoutStrategyRetry extends InstallTimeoutStrategy {
  /// Creates an [InstallTimeoutStrategyRetry].
  const new(this.retries)
    : assert(retries > 0, "Retries count must be greater than zero");

  /// Number of retries after the initial timeout (must be `> 0`).
  final int retries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallTimeoutStrategyRetry && retries == other.retries;

  @override
  int get hashCode => Object.hash(InstallTimeoutStrategyRetry, retries);

  @override
  String toString() => "InstallTimeoutStrategy.retry($retries)";
}

/// Constraints controlling when a session may be committed on Android 14+
/// (API 34+) with [InstallerType.sessionBased].
@immutable
final class InstallConstraints {
  /// Creates an [InstallConstraints].
  const new({
    required this.timeout,
    this.isAppNotForegroundRequired = false,
    this.isAppNotInteractingRequired = false,
    this.isAppNotTopVisibleRequired = false,
    this.isDeviceIdleRequired = false,
    this.isNotInCallRequired = false,
    this.timeoutStrategy = const .fail(),
  });

  /// Preset constraints suitable for a gentle update (requires the target app
  /// not to be interacting with the user).
  const new gentleUpdate({
    required this.timeout,
    this.timeoutStrategy = const .fail(),
  }) : isAppNotForegroundRequired = false,
       isAppNotInteractingRequired = true,
       isAppNotTopVisibleRequired = false,
       isDeviceIdleRequired = false,
       isNotInCallRequired = false;

  /// No install constraints (Ackpine's default).
  static const InstallConstraints none = InstallConstraints(timeout: .zero);

  /// Maximum duration to wait for constraints to be satisfied.
  final Duration timeout;

  /// Require the target app not to be in the foreground.
  final bool isAppNotForegroundRequired;

  /// Require the target app not to be interacting with the user.
  final bool isAppNotInteractingRequired;

  /// Require the target app not to be top-visible to the user.
  final bool isAppNotTopVisibleRequired;

  /// Require the device to be idle.
  final bool isDeviceIdleRequired;

  /// Require no ongoing call on the device.
  final bool isNotInCallRequired;

  /// Strategy used if [timeout] elapses before constraints are met.
  final InstallTimeoutStrategy timeoutStrategy;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallConstraints &&
          timeout == other.timeout &&
          isAppNotForegroundRequired == other.isAppNotForegroundRequired &&
          isAppNotInteractingRequired == other.isAppNotInteractingRequired &&
          isAppNotTopVisibleRequired == other.isAppNotTopVisibleRequired &&
          isDeviceIdleRequired == other.isDeviceIdleRequired &&
          isNotInCallRequired == other.isNotInCallRequired &&
          timeoutStrategy == other.timeoutStrategy;

  @override
  int get hashCode => Object.hash(
    timeout,
    isAppNotForegroundRequired,
    isAppNotInteractingRequired,
    isAppNotTopVisibleRequired,
    isDeviceIdleRequired,
    isNotInCallRequired,
    timeoutStrategy,
  );

  @override
  String toString() =>
      "InstallConstraints("
      "timeout: $timeout, "
      "isAppNotForegroundRequired: $isAppNotForegroundRequired, "
      "isAppNotInteractingRequired: $isAppNotInteractingRequired, "
      "isAppNotTopVisibleRequired: $isAppNotTopVisibleRequired, "
      "isDeviceIdleRequired: $isDeviceIdleRequired, "
      "isNotInCallRequired: $isNotInCallRequired, "
      "timeoutStrategy: $timeoutStrategy"
      ")";
}

/// Parameters for creating a single-APK install session (Ackpine basic flavor).
@immutable
final class InstallParameters {
  /// Creates an [InstallParameters] with Ackpine `0.27.0` defaults.
  const new({
    required this.apk,
    this.installerType = .defaultType,
    this.confirmation = .deferred,
    this.notificationData = .defaultData,
    this.name = "",
    this.requireUserAction = true,
    this.installMode = const .full(),
    this.preapproval,
    this.constraints = .none,
    this.requestUpdateOwnership = false,
    this.packageSource = .unspecified,
  });

  /// URI of the APK to install (`content://` or `file://`).
  final Uri apk;

  /// Package installer backend type. Defaults to [InstallerType.defaultType].
  final InstallerType installerType;

  /// Confirmation strategy. Defaults to [Confirmation.deferred].
  final Confirmation confirmation;

  /// Notification metadata used when [confirmation] is [Confirmation.deferred].
  final NotificationData notificationData;

  /// Optional human-readable name for the session (for example, the APK file
  /// name). Defaults to `""`.
  final String name;

  /// Whether user confirmation is required. Defaults to `true`.
  ///
  /// Setting this to `false` corresponds to Ackpine's delicate
  /// `requireUserAction = false` API and only takes effect when allowed by
  /// Android (API 31+, update of an owned app, `UPDATE_PACKAGES_WITHOUT_USER_ACTION`).
  final bool requireUserAction;

  /// Install mode. Defaults to [InstallMode.full].
  final InstallMode installMode;

  /// Optional pre-commit approval details (API 34+, session-based installer).
  final InstallPreapproval? preapproval;

  /// Install constraints (API 34+, session-based installer). Defaults to
  /// [InstallConstraints.none].
  final InstallConstraints constraints;

  /// Whether to request update ownership on Android 14+ (API 34+). Defaults to
  /// `false`.
  final bool requestUpdateOwnership;

  /// Package source hint (API 33+, session-based installer). Defaults to
  /// [PackageSource.unspecified].
  final PackageSource packageSource;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallParameters &&
          apk == other.apk &&
          installerType == other.installerType &&
          confirmation == other.confirmation &&
          notificationData == other.notificationData &&
          name == other.name &&
          requireUserAction == other.requireUserAction &&
          installMode == other.installMode &&
          preapproval == other.preapproval &&
          constraints == other.constraints &&
          requestUpdateOwnership == other.requestUpdateOwnership &&
          packageSource == other.packageSource;

  @override
  int get hashCode => Object.hash(
    apk,
    installerType,
    confirmation,
    notificationData,
    name,
    requireUserAction,
    installMode,
    preapproval,
    constraints,
    requestUpdateOwnership,
    packageSource,
  );

  @override
  String toString() =>
      "InstallParameters("
      "apk: $apk, "
      "installerType: $installerType, "
      "confirmation: $confirmation, "
      "notificationData: $notificationData, "
      "name: $name, "
      "requireUserAction: $requireUserAction, "
      "installMode: $installMode, "
      "preapproval: $preapproval, "
      "constraints: $constraints, "
      "requestUpdateOwnership: $requestUpdateOwnership, "
      "packageSource: $packageSource"
      ")";
}
