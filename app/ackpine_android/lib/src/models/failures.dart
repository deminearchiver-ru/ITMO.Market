import 'package:flutter/foundation.dart';

/// Base sealed class for Ackpine session failures.
@immutable
sealed class AckpineFailure {
  const new({this.message});

  /// Optional diagnostic message from Android or Ackpine.
  final String? message;
}

/// Failure causes reported by an install session.
@immutable
sealed class InstallFailure extends AckpineFailure {
  const new({super.message});

  /// Generic or uncategorized install failure.
  const factory generic({String? message}) = InstallFailureGeneric;

  /// Installation was aborted by the user or system.
  const factory aborted({String? message}) = InstallFailureAborted;

  /// Installation was blocked (for example, by device policy or Play Protect).
  const factory blocked({String? message, String? otherPackageName}) =
      InstallFailureBlocked;

  /// Installation conflicted with an existing package.
  const factory conflict({String? message, String? otherPackageName}) =
      InstallFailureConflict;

  /// Installation failed due to an unexpected Java/Kotlin exception.
  const factory exceptional({required String exceptionType, String? message}) =
      InstallFailureExceptional;

  /// Package is incompatible with the device.
  const factory incompatible({String? message}) = InstallFailureIncompatible;

  /// Package archive or parameters are invalid.
  const factory invalid({String? message}) = InstallFailureInvalid;

  /// Installation failed due to insufficient or unavailable storage.
  const factory storage({String? message, String? storagePath}) =
      InstallFailureStorage;

  /// Installation timed out waiting for constraints or commit.
  const factory timeout({String? message}) = InstallFailureTimeout;
}

/// Generic install failure.
@immutable
final class InstallFailureGeneric extends InstallFailure {
  /// Creates an [InstallFailureGeneric].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureGeneric && message == other.message;

  @override
  int get hashCode => Object.hash(InstallFailureGeneric, message);

  @override
  String toString() => "InstallFailure.generic(message: $message)";
}

/// Install aborted failure.
@immutable
final class InstallFailureAborted extends InstallFailure {
  /// Creates an [InstallFailureAborted].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureAborted && message == other.message;

  @override
  int get hashCode => Object.hash(InstallFailureAborted, message);

  @override
  String toString() => "InstallFailure.aborted(message: $message)";
}

/// Install blocked failure.
@immutable
final class InstallFailureBlocked extends InstallFailure {
  /// Creates an [InstallFailureBlocked].
  const new({super.message, this.otherPackageName});

  /// Name of the blocking package, if reported by Android.
  final String? otherPackageName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureBlocked &&
          message == other.message &&
          otherPackageName == other.otherPackageName;

  @override
  int get hashCode =>
      Object.hash(InstallFailureBlocked, message, otherPackageName);

  @override
  String toString() =>
      "InstallFailure.blocked("
      "message: $message, "
      "otherPackageName: $otherPackageName"
      ")";
}

/// Install conflict failure.
@immutable
final class InstallFailureConflict extends InstallFailure {
  /// Creates an [InstallFailureConflict].
  const new({super.message, this.otherPackageName});

  /// Name of the conflicting package, if reported by Android.
  final String? otherPackageName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureConflict &&
          message == other.message &&
          otherPackageName == other.otherPackageName;

  @override
  int get hashCode =>
      Object.hash(InstallFailureConflict, message, otherPackageName);

  @override
  String toString() =>
      "InstallFailure.conflict("
      "message: $message, "
      "otherPackageName: $otherPackageName"
      ")";
}

/// Install failure caused by an Android/JVM exception.
@immutable
final class InstallFailureExceptional extends InstallFailure {
  /// Creates an [InstallFailureExceptional].
  const new({required this.exceptionType, super.message});

  /// Fully-qualified Java/Kotlin exception class name.
  final String exceptionType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureExceptional &&
          exceptionType == other.exceptionType &&
          message == other.message;

  @override
  int get hashCode =>
      Object.hash(InstallFailureExceptional, exceptionType, message);

  @override
  String toString() =>
      "InstallFailure.exceptional("
      "exceptionType: $exceptionType, "
      "message: $message"
      ")";
}

/// Install incompatible package failure.
@immutable
final class InstallFailureIncompatible extends InstallFailure {
  /// Creates an [InstallFailureIncompatible].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureIncompatible && message == other.message;

  @override
  int get hashCode => Object.hash(InstallFailureIncompatible, message);

  @override
  String toString() => "InstallFailure.incompatible(message: $message)";
}

/// Install invalid package failure.
@immutable
final class InstallFailureInvalid extends InstallFailure {
  /// Creates an [InstallFailureInvalid].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureInvalid && message == other.message;

  @override
  int get hashCode => Object.hash(InstallFailureInvalid, message);

  @override
  String toString() => "InstallFailure.invalid(message: $message)";
}

/// Install storage failure.
@immutable
final class InstallFailureStorage extends InstallFailure {
  /// Creates an [InstallFailureStorage].
  const new({super.message, this.storagePath});

  /// Storage path reported by Android, if available.
  final String? storagePath;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureStorage &&
          message == other.message &&
          storagePath == other.storagePath;

  @override
  int get hashCode => Object.hash(InstallFailureStorage, message, storagePath);

  @override
  String toString() =>
      "InstallFailure.storage("
      "message: $message, "
      "storagePath: $storagePath"
      ")";
}

/// Install timeout failure.
@immutable
final class InstallFailureTimeout extends InstallFailure {
  /// Creates an [InstallFailureTimeout].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InstallFailureTimeout && message == other.message;

  @override
  int get hashCode => Object.hash(InstallFailureTimeout, message);

  @override
  String toString() => "InstallFailure.timeout(message: $message)";
}

/// Failure causes reported by an uninstall session.
@immutable
sealed class UninstallFailure extends AckpineFailure {
  const new({super.message});

  /// Generic or uncategorized uninstall failure.
  const factory generic({String? message}) = UninstallFailureGeneric;

  /// Uninstallation was aborted by the user or system.
  const factory aborted({String? message}) = UninstallFailureAborted;

  /// Uninstallation was blocked (for example, by device admin).
  const factory blocked({String? message, String? otherPackageName}) =
      UninstallFailureBlocked;

  /// Uninstallation conflicted with another package (for example, shared
  /// library dependency).
  const factory conflict({String? message, String? otherPackageName}) =
      UninstallFailureConflict;

  /// Uninstallation failed due to an unexpected Java/Kotlin exception.
  const factory exceptional({required String exceptionType, String? message}) =
      UninstallFailureExceptional;

  /// Requested uninstall operation is unsupported.
  const factory unsupported({String? message}) = UninstallFailureUnsupported;
}

/// Generic uninstall failure.
@immutable
final class UninstallFailureGeneric extends UninstallFailure {
  /// Creates an [UninstallFailureGeneric].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureGeneric && message == other.message;

  @override
  int get hashCode => Object.hash(UninstallFailureGeneric, message);

  @override
  String toString() => "UninstallFailure.generic(message: $message)";
}

/// Uninstall aborted failure.
@immutable
final class UninstallFailureAborted extends UninstallFailure {
  /// Creates an [UninstallFailureAborted].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureAborted && message == other.message;

  @override
  int get hashCode => Object.hash(UninstallFailureAborted, message);

  @override
  String toString() => "UninstallFailure.aborted(message: $message)";
}

/// Uninstall blocked failure.
@immutable
final class UninstallFailureBlocked extends UninstallFailure {
  /// Creates an [UninstallFailureBlocked].
  const new({super.message, this.otherPackageName});

  /// Name of the blocking package, if reported by Android.
  final String? otherPackageName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureBlocked &&
          message == other.message &&
          otherPackageName == other.otherPackageName;

  @override
  int get hashCode =>
      Object.hash(UninstallFailureBlocked, message, otherPackageName);

  @override
  String toString() =>
      "UninstallFailure.blocked("
      "message: $message, "
      "otherPackageName: $otherPackageName"
      ")";
}

/// Uninstall conflict failure.
@immutable
final class UninstallFailureConflict extends UninstallFailure {
  /// Creates an [UninstallFailureConflict].
  const new({super.message, this.otherPackageName});

  /// Name of the conflicting package, if reported by Android.
  final String? otherPackageName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureConflict &&
          message == other.message &&
          otherPackageName == other.otherPackageName;

  @override
  int get hashCode =>
      Object.hash(UninstallFailureConflict, message, otherPackageName);

  @override
  String toString() =>
      "UninstallFailure.conflict("
      "message: $message, "
      "otherPackageName: $otherPackageName"
      ")";
}

/// Uninstall failure caused by an Android/JVM exception.
@immutable
final class UninstallFailureExceptional extends UninstallFailure {
  /// Creates an [UninstallFailureExceptional].
  const new({required this.exceptionType, super.message});

  /// Fully-qualified Java/Kotlin exception class name.
  final String exceptionType;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureExceptional &&
          exceptionType == other.exceptionType &&
          message == other.message;

  @override
  int get hashCode =>
      Object.hash(UninstallFailureExceptional, exceptionType, message);

  @override
  String toString() =>
      "UninstallFailure.exceptional("
      "exceptionType: $exceptionType, "
      "message: $message"
      ")";
}

/// Uninstall unsupported failure.
@immutable
final class UninstallFailureUnsupported extends UninstallFailure {
  /// Creates an [UninstallFailureUnsupported].
  const new({super.message});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UninstallFailureUnsupported && message == other.message;

  @override
  int get hashCode => Object.hash(UninstallFailureUnsupported, message);

  @override
  String toString() => "UninstallFailure.unsupported(message: $message)";
}
