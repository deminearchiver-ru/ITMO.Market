import 'package:flutter/foundation.dart';

import 'failures.dart';

/// Progress snapshot reported by an install session.
@immutable
final class SessionProgress {
  /// Creates a [SessionProgress].
  const new({this.progress = 0, this.max = 100});

  /// Current progress value.
  final int progress;

  /// Maximum progress value.
  final int max;

  /// Normalized progress in the range `[0.0, 1.0]`.
  double get fraction => max > 0 ? (progress / max).clamp(0.0, 1.0) : 0.0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionProgress &&
          progress == other.progress &&
          max == other.max;

  @override
  int get hashCode => Object.hash(progress, max);

  @override
  String toString() => "SessionProgress(progress: $progress, max: $max)";
}

/// Lifecycle state of an Ackpine session.
@immutable
sealed class SessionState<F extends AckpineFailure> {
  const new();

  /// Whether this state is terminal ([SessionCancelled], [SessionSucceeded],
  /// or [SessionFailed]).
  bool get isTerminal => this is SessionTerminalState<F>;

  /// Whether this state represents completion ([SessionSucceeded] or
  /// [SessionFailed]).
  bool get isCompleted => this is SessionCompletedState<F>;
}

/// Session is created and has not been launched yet.
@immutable
final class SessionPending<F extends AckpineFailure> extends SessionState<F> {
  /// Creates a [SessionPending].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionPending<F>;

  @override
  int get hashCode => (SessionPending<F>).hashCode;

  @override
  String toString() => "SessionPending()";
}

/// Session is actively preparing (for example, writing APK bytes).
@immutable
final class SessionActive<F extends AckpineFailure> extends SessionState<F> {
  /// Creates a [SessionActive].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionActive<F>;

  @override
  int get hashCode => (SessionActive<F>).hashCode;

  @override
  String toString() => "SessionActive()";
}

/// Session is prepared and awaiting `commit`.
@immutable
final class SessionAwaiting<F extends AckpineFailure> extends SessionState<F> {
  /// Creates a [SessionAwaiting].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionAwaiting<F>;

  @override
  int get hashCode => (SessionAwaiting<F>).hashCode;

  @override
  String toString() => "SessionAwaiting()";
}

/// Session has been committed and is awaiting confirmation/system completion.
@immutable
final class SessionCommitted<F extends AckpineFailure> extends SessionState<F> {
  /// Creates a [SessionCommitted].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionCommitted<F>;

  @override
  int get hashCode => (SessionCommitted<F>).hashCode;

  @override
  String toString() => "SessionCommitted()";
}

/// Marker sealed base for terminal session states.
@immutable
sealed class SessionTerminalState<F extends AckpineFailure>
    extends SessionState<F> {
  const new();
}

/// Session was cancelled.
@immutable
final class SessionCancelled<F extends AckpineFailure>
    extends SessionTerminalState<F> {
  /// Creates a [SessionCancelled].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionCancelled<F>;

  @override
  int get hashCode => (SessionCancelled<F>).hashCode;

  @override
  String toString() => "SessionCancelled()";
}

/// Terminal outcome for a completed (non-cancelled) session.
@immutable
sealed class SessionCompletedState<F extends AckpineFailure>
    extends SessionTerminalState<F> {
  const new();
}

/// Session completed successfully.
@immutable
final class SessionSucceeded<F extends AckpineFailure>
    extends SessionCompletedState<F> {
  /// Creates a [SessionSucceeded].
  const new();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SessionSucceeded<F>;

  @override
  int get hashCode => (SessionSucceeded<F>).hashCode;

  @override
  String toString() => "SessionSucceeded()";
}

/// Session completed with [failure].
@immutable
final class SessionFailed<F extends AckpineFailure>
    extends SessionCompletedState<F> {
  /// Creates a [SessionFailed].
  const new(this.failure);

  /// The failure reported by Ackpine.
  final F failure;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionFailed<F> && failure == other.failure;

  @override
  int get hashCode => Object.hash(SessionFailed<F>, failure);

  @override
  String toString() => "SessionFailed(failure: $failure)";
}
