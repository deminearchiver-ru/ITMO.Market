/// Severity level of an Ackpine runtime log event.
enum AckpineLogLevel {
  /// Fine-grained diagnostic detail.
  verbose,

  /// Diagnostic messages useful for troubleshooting.
  debug,

  /// Messages about normal operation and notable events.
  info,

  /// Unexpected or recoverable conditions.
  warn,

  /// Failures or invalid conditions.
  error,
}

/// Callback receiving formatted Ackpine runtime log events.
typedef AckpineLogger = void Function(
  AckpineLogLevel level,
  String tag,
  String message, {
  String? errorType,
  String? errorMessage,
});
