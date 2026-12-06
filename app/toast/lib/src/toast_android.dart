import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

import 'toast_bindings.g.dart' as bindings;
import 'toast_duration.dart';
import 'toast_platform.dart';

/// The Android implementation of [ToastPlatform] backed by JNIgen.
class ToastAndroid extends ToastPlatform {
  /// Registers this class as the default instance of [ToastPlatform].
  ///
  /// Called automatically by Flutter's plugin registrant on the root isolate.
  /// Call manually once inside any spawned background isolate before invoking
  /// `Toast.show` or `Toast.cancel`.
  static void registerWith() {
    ToastPlatform.instance = ToastAndroid();
  }

  @override
  void show(String message, {ToastDuration duration = .short}) =>
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jMessage = message.toJString()..releasedBy(arena);
        bindings.ToastPlugin.show(context, jMessage, duration == .long);
      });

  @override
  void cancel() => bindings.ToastPlugin.cancel();
}
