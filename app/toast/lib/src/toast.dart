import 'toast_duration.dart';
import 'toast_platform.dart';

/// Consumer-facing API for displaying and cancelling native toast messages.
abstract final class Toast {
  /// Displays a native toast containing [message] for the given [duration].
  ///
  /// When [cancelCurrent] is `true`, any currently visible or queued toasts
  /// are cancelled before enqueueing the new toast. Defaults to `false` so
  /// consumers retain explicit control via [cancel].
  static void show(
    String message, {
    ToastDuration duration = .short,
    bool cancelCurrent = false,
  }) {
    if (cancelCurrent) {
      ToastPlatform.instance.cancel();
    }
    ToastPlatform.instance.show(message, duration: duration);
  }

  /// Cancels any currently displayed or queued toasts created by this plugin.
  static void cancel() => ToastPlatform.instance.cancel();
}
