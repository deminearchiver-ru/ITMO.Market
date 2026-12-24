import 'android_package_installer_manager_platform.dart';

/// Default fallback implementation of
/// [AndroidPackageInstallerManagerPlatform] used on non-Android platforms and
/// unregistered isolates.
///
/// Overrides no methods so every operation falls back to
/// [AndroidPackageInstallerManagerPlatform]'s default [UnimplementedError]
/// implementation.
final class AndroidPackageInstallerManagerDefault
    extends AndroidPackageInstallerManagerPlatform;
