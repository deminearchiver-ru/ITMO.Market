/// Base exception thrown by Ackpine operations.
class AckpineException implements Exception {
  /// Creates an [AckpineException].
  const new(this.message, {this.javaExceptionType});

  /// Human-readable error message.
  final String message;

  /// Optional fully-qualified Java/Kotlin exception class name from Android.
  final String? javaExceptionType;

  @override
  String toString() {
    if (javaExceptionType != null) {
      return "AckpineException($javaExceptionType): $message";
    }
    return "AckpineException: $message";
  }
}

/// Thrown when awaiting a session that was cancelled before completion.
final class SessionCancelledException extends AckpineException {
  /// Creates a [SessionCancelledException] for [sessionId].
  const new(this.sessionId)
    : super("Ackpine session $sessionId was cancelled.");

  /// UUID string of the cancelled session.
  final String sessionId;

  @override
  String toString() => "SessionCancelledException(sessionId: $sessionId)";
}

/// Thrown when an exact-version uninstall with
/// `VersionedUninstallPolicy.strict` is not supported on the current Android
/// API level.
final class VersionedUninstallNotSupportedException extends AckpineException {
  /// Creates a [VersionedUninstallNotSupportedException].
  const new(super.message)
    : super(
        javaExceptionType: "ru.solrudev.ackpine.exceptions.VersionedUninstallNotSupportedException",
      );

  @override
  String toString() => "VersionedUninstallNotSupportedException: $message";
}
