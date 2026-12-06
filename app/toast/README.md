# toast

Local Android toast Flutter plugin backed by a Kotlin wrapper (`ToastPlugin`) and JNIgen bindings.

## Public API

Only three layers are exposed from `package:toast/toast.dart` (generated JNI bindings remain private in `lib/src/`):

- `ToastPlatform` — `plugin_platform_interface` base class (`ToastPlatform.instance`).
- `ToastAndroid` — Android JNI implementation registered automatically on the root isolate via `dartPluginClass`.
- `Toast` & `ToastDuration` — consumer-facing API (`Toast.show(...)`, `Toast.cancel()`).

```dart
import 'package:toast/toast.dart';

Toast.show("Added to queue");
Toast.show("Download failed", duration: .long);

// Replace an active toast explicitly:
Toast.cancel();
Toast.show("Updated");
// Or via shorthand:
Toast.show("Updated", cancelCurrent: true);
```

## Background Isolates

Calls are dispatched onto Android's main `Looper` in Kotlin (`Handler(Looper.getMainLooper())`), so `Toast` can be used from background Dart isolates after registering the Android platform instance once in that isolate:

```dart
await Isolate.run(() {
  ToastAndroid.registerWith();
  Toast.show("From background isolate");
});
```

## Regenerating JNI Bindings

After modifying `ToastPlugin.kt`, regenerate `lib/src/toast_bindings.g.dart`:

```bash
cd packages/toast/example && flutter pub get
cd .. && dart run tool/jnigen.dart
```
