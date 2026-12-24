# `android_package_installer_manager`

Combined Android `PackageManager` and `PackageInstaller` Flutter plugin backed by Kotlin, JNI, and JNIgen (`jni: ^1.3.0`, `jni_flutter: ^1.1.1`, `jnigen: ^1.1.1`).

Unifies the functionality of [`ImranR98/android_package_manager`](https://github.com/ImranR98/android_package_manager) and [`ImranR98/android_package_installer`](https://github.com/ImranR98/android_package_installer) over a pure JNI architecture (no `MethodChannel`, no `ActivityAware`, and zero host `MainActivity` intent-filter boilerplate).

## Architecture

- `AndroidPackageInstallerManagerPlatform`: `PlatformInterface` base class whose methods default to throwing `UnimplementedError`.
- `AndroidPackageInstallerManagerDefault`: Non-Android / unregistered-isolate fallback.
- `AndroidPackageInstallerManagerAndroid`: Android JNI implementation (`dartPluginClass` + `ffiPlugin: true`) wrapping private allowlisted JNIgen bindings (`lib/src/android_package_installer_manager_bindings.g.dart`).
- `AndroidPackageManager`: Synchronous consumer facade for Android `PackageManager` APIs (plus async `requestChecksums`).
- `AndroidPackageInstaller`: Non-blocking async consumer facade (`installApk`, `installApks`) backed by a dedicated Kotlin I/O executor, an explicit manifest-registered `InstallResultReceiver` (`android:exported="false"`), and an `$async: true` JNI callback proxy so Android's main Looper and Flutter's UI thread never block.

## Usage

```dart
import 'package:android_package_installer_manager/android_package_installer_manager.dart';

const pm = AndroidPackageManager.instance;
const installer = AndroidPackageInstaller.instance;

final info = pm.getPackageInfo(
  packageName: "com.example.app",
  flags: PackageInfoFlags(const {.getSigningCertificates}),
);

final status = await installer.installApk(
  apkFilePath: "/path/to/app.apk",
);
```

## Background Isolates

On Android's root isolate, Flutter registers `AndroidPackageInstallerManagerAndroid` automatically. Inside spawned background Dart isolates (recommended for heavy synchronous queries such as `getInstalledPackages` or batch icon encoding), call `registerWith()` once:

```dart
await Isolate.run(() {
  AndroidPackageInstallerManagerAndroid.registerWith();
  return AndroidPackageManager.instance.getInstalledPackages();
});
```

## Host App Permissions

This plugin does not auto-merge sensitive permissions into host apps. Declare the permissions your host app needs in `<app>/android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Required for installing APKs via AndroidPackageInstaller -->
<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />

<!-- Optional: required on Android 11+ (API 30+) to query all installed packages -->
<uses-permission android:name="android.permission.QUERY_ALL_PACKAGES" />
```

## Regenerating JNIgen Bindings

```bash
cd example && flutter build apk --debug
cd .. && dart run tool/jnigen.dart
```
