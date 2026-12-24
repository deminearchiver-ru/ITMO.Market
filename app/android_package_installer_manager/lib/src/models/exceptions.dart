/// Base exception thrown by Android PackageManager / PackageInstaller JNI
/// operations.
class AndroidPackageException implements Exception {
  /// Creates an [AndroidPackageException].
  const new(this.message, {this.javaExceptionType});

  /// Human-readable error message.
  final String message;

  /// Optional fully-qualified Java/Kotlin exception class name from Android.
  final String? javaExceptionType;

  @override
  String toString() => javaExceptionType != null
      ? "AndroidPackageException($javaExceptionType): $message"
      : "AndroidPackageException: $message";
}

/// Thrown when Android reports `PackageManager.NameNotFoundException` on an
/// operation that requires the target package or component to exist.
final class PackageNameNotFoundException extends AndroidPackageException {
  /// Creates a [PackageNameNotFoundException].
  const new(super.message)
    : super(
        javaExceptionType:
            r"android.content.pm.PackageManager$NameNotFoundException",
      );

  @override
  String toString() => "PackageNameNotFoundException: $message";
}

/// Thrown when Android denies a privileged operation with
/// `java.lang.SecurityException`.
final class PackageSecurityException extends AndroidPackageException {
  /// Creates a [PackageSecurityException].
  const new(super.message)
    : super(javaExceptionType: "java.lang.SecurityException");

  @override
  String toString() => "PackageSecurityException: $message";
}

/// Thrown when an operation requires a newer Android API level than the
/// current device.
final class PackageUnsupportedApiException extends AndroidPackageException {
  /// Creates a [PackageUnsupportedApiException].
  const new(super.message)
    : super(javaExceptionType: "java.lang.UnsupportedOperationException");

  @override
  String toString() => "PackageUnsupportedApiException: $message";
}
