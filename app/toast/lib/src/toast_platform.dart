import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'toast_duration.dart';

/// Platform interface for displaying native toast notifications.
///
/// Platform-specific implementations should extend this class rather than
/// implement it, as new methods may be added in future versions.
abstract class ToastPlatform extends PlatformInterface {
  /// Constructs a [ToastPlatform].
  new() : super(token: _token);

  static final Object _token = Object();

  static ToastPlatform _instance = _NoopToastPlatform();

  /// The default instance of [ToastPlatform] to use.
  ///
  /// Defaults to a no-op implementation on unsupported platforms and in
  /// unregistered isolates (such as host-side unit/widget tests). On Android,
  /// Flutter automatically calls `ToastAndroid.registerWith` on the root
  /// isolate.
  static ToastPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ToastPlatform] when they register
  /// themselves.
  static set instance(ToastPlatform instance) {
    PlatformInterface.verify(instance, _token);
    _instance = instance;
  }

  /// Displays a toast with [message] for the given [duration].
  void show(String message, {ToastDuration duration = .short});

  /// Cancels any currently displayed or queued toasts created by this plugin.
  void cancel();
}

final class _NoopToastPlatform extends ToastPlatform {
  @override
  void show(String message, {ToastDuration duration = .short}) {}

  @override
  void cancel() {}
}
