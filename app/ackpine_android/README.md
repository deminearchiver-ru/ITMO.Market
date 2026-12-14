# `ackpine_android`

Android package installer and uninstaller Flutter plugin wrapping the **basic flavor** of [Ackpine `0.27.0`](https://ackpine.solrudev.ru) (`ru.solrudev.ackpine:ackpine-core:0.27.0`) over Kotlin, JNI, and JNIgen (`jni: ^1.2.1`, `jni_flutter: ^1.1.0`, `jnigen: ^1.1.1`).

## Scope (Basic Flavor)

Includes the complete `ackpine-core` API:
- Global configuration (`Ackpine.deleteNotificationChannel`, `Ackpine.enableLogcatLogger`, `Ackpine.setLogger`).
- Capability inspection (`Ackpine.packageInstaller.getCapabilities`, `Ackpine.packageUninstaller.getCapabilities`).
- Single-APK install sessions (`InstallParameters` using Dart `Uri` for `apk` and `InstallPreapproval.icon`, `InstallMode`, `InstallConstraints`, `PackageSource`, `Confirmation`, `NotificationData`, passive `states` & `progress` streams, manual `launch`/`commit`/`cancel`, and `awaitResult()`).
- Package uninstall sessions (`UninstallParameters`, `UninstallVersion`, `VersionedUninstallPolicy`, `states`, `launch`/`commit`/`cancel`, and `awaitResult()`).

Intentionally excludes split APKs (`ackpine-splits`), privileged/pluggable backends (`ackpine-shizuku`, `ackpine-dhizuku`, `ackpine-libsu`, `AckpinePlugin*`), `ackpine-assets`, and `ackpine-ktx` / Kotlin coroutines.

## Architecture

- `AckpinePlatform`: `PlatformInterface` base class whose methods default to throwing `UnimplementedError`.
- `AckpineDefault`: Default non-Android fallback (`AckpinePlatform.instance`), overriding no methods.
- `AckpineAndroid`: Android JNI implementation wrapping private allowlisted JNIgen bindings (`lib/src/ackpine_bindings.g.dart`) of a thin Kotlin facade (`AckpinePlugin.kt`). Every native callback proxy runs with `$async => true` so Android's main Looper and Ackpine worker threads are never blocked.
- `Ackpine` / `PackageInstaller` / `PackageUninstaller` / `InstallSession` / `UninstallSession`: Stateless UUID-keyed consumer API.

## Background Isolates

On Android's root isolate, Flutter registers `AckpineAndroid` automatically. Inside any spawned background isolate, call `AckpineAndroid.registerWith()` once before invoking `Ackpine` APIs.

## Regenerating JNIgen Bindings

```bash
cd example && flutter build apk --debug
cd .. && dart run tool/jnigen.dart
```

## Host App Notes

`ackpine-core`'s AAR manifest automatically merges the required install/uninstall permissions, confirmation activities, broadcast receivers, and `AckpineInitializer`. If installing APKs shared via `content://` URIs from your app's private storage, configure an AndroidX `FileProvider` in the host app as documented in Ackpine's documentation.
