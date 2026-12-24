import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:jni/jni.dart';
import 'package:jni_flutter/jni_flutter.dart';

import 'android_package_installer_manager_bindings.g.dart' as bindings;
import 'android_package_installer_manager_platform.dart';
import 'models/activity_info.dart';
import 'models/application_info.dart';
import 'models/component_name.dart';
import 'models/enums.dart';
import 'models/exceptions.dart';
import 'models/extra_info.dart';
import 'models/feature_info.dart';
import 'models/flags.dart';
import 'models/installer_models.dart';
import 'models/instrumentation_info.dart';
import 'models/json_parsing.dart';
import 'models/package_info.dart';
import 'models/permission_info.dart';
import 'models/provider_info.dart';
import 'models/service_info.dart';
import 'models/signing_info.dart';

/// Android implementation of [AndroidPackageInstallerManagerPlatform] backed by
/// Kotlin, JNI, and JNIgen.
class AndroidPackageInstallerManagerAndroid
    extends AndroidPackageInstallerManagerPlatform {
  /// Registers this class as the default instance of
  /// [AndroidPackageInstallerManagerPlatform].
  ///
  /// Called automatically by Flutter's plugin registrant on the root isolate.
  /// Call manually once inside any spawned background isolate before invoking
  /// `AndroidPackageManager` or `AndroidPackageInstaller` APIs.
  static void registerWith() {
    AndroidPackageInstallerManagerPlatform.instance =
        AndroidPackageInstallerManagerAndroid();
  }

  // --- PackageInstaller API ---

  @override
  Future<PackageInstallerStatus> installApks(
    List<String> apkFilePaths, {
    InstallOptions options = .defaults,
  }) {
    if (apkFilePaths.isEmpty) {
      return Future.value(.failureInvalid);
    }
    final completer = Completer<PackageInstallerStatus>();
    try {
      _runJni(() {
        using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPaths = _toJStringArray(apkFilePaths, arena);
          final jAppPackageName = options.appPackageName?.toJString()
            ?..releasedBy(arena);
          final callback = bindings.InstallResultCallback.implement(
            bindings.$InstallResultCallback(
              onResult: (statusCode, jMessage) {
                jMessage?.release();
                if (!completer.isCompleted) {
                  completer.complete(
                    PackageInstallerStatus.fromCode(statusCode),
                  );
                }
              },
              onResult$async: true,
            ),
          )..releasedBy(arena);
          bindings.AndroidPackagePlugin.installApks(
            context,
            jPaths,
            options.installMode.code,
            options.installReason.code,
            options.requireUserAction,
            options.packageSource.code,
            options.requestUpdateOwnership,
            jAppPackageName,
            options.dontKillApp,
            callback,
          );
        });
      });
    } on Object catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
    return completer.future;
  }

  @override
  Future<PackageInstallerStatus> uninstallPackage(String packageName) {
    final trimmed = packageName.trim();
    if (trimmed.isEmpty) {
      return Future.value(.failureInvalid);
    }
    final completer = Completer<PackageInstallerStatus>();
    try {
      _runJni(() {
        using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPackageName = trimmed.toJString()..releasedBy(arena);
          final callback = bindings.InstallResultCallback.implement(
            bindings.$InstallResultCallback(
              onResult: (statusCode, jMessage) {
                jMessage?.release();
                if (!completer.isCompleted) {
                  completer.complete(
                    PackageInstallerStatus.fromCode(statusCode),
                  );
                }
              },
              onResult$async: true,
            ),
          )..releasedBy(arena);
          bindings.AndroidPackagePlugin.uninstallPackage(
            context,
            jPackageName,
            callback,
          );
        });
      });
    } on Object catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
    return completer.future;
  }

  @override
  String getCacheDirectoryPath() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPath = bindings.AndroidPackagePlugin.getCacheDirectoryPath(
        context,
      );
      return jPath.toDartString(releaseOriginal: true);
    }),
  );

  @override
  List<String> getSupportedAbis() => _runJni(
    () => _fromJStringArray(bindings.AndroidPackagePlugin.supportedAbis),
  );

  @override
  bool openInstallUnknownAppsSettings() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      return bindings.AndroidPackagePlugin.openInstallUnknownAppsSettings(
        context,
      );
    }),
  );

  // --- PackageManager: Package & Application queries ---

  @override
  PackageInfo? getPackageInfo({
    required String packageName,
    PackageInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getPackageInfoJson(
        context,
        jPackageName,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, PackageInfo.fromJson);
    }),
  );

  @override
  PackageInfo? getPackageArchiveInfo({
    required String archiveFilePath,
    PackageInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPath = archiveFilePath.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getPackageArchiveInfoJson(
        context,
        jPath,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, PackageInfo.fromJson);
    }),
  );

  @override
  List<PackageInfo> getInstalledPackages({PackageInfoFlags? flags}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getInstalledPackagesJson(
        context,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, PackageInfo.fromJson);
    }),
  );

  @override
  ApplicationInfo? getApplicationInfo({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getApplicationInfoJson(
        context,
        jPackageName,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ApplicationInfo.fromJson);
    }),
  );

  @override
  List<ApplicationInfo> getInstalledApplications({
    ApplicationInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getInstalledApplicationsJson(
        context,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, ApplicationInfo.fromJson);
    }),
  );

  @override
  String? getApplicationLabel({
    required String packageName,
    ApplicationInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jLabel = bindings.AndroidPackagePlugin.getApplicationLabel(
        context,
        jPackageName,
        flags?.flags ?? 0,
      );
      return jLabel?.toDartString(releaseOriginal: true);
    }),
  );

  // --- PackageManager: Drawables ---

  @override
  Uint8List? getApplicationIcon({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getApplicationIcon(
        context,
        jPackageName,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  Uint8List? getApplicationBanner({
    required String packageName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getApplicationBanner(
        context,
        jPackageName,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  Uint8List? getDefaultActivityIcon({
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getDefaultActivityIcon(
        context,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  Uint8List? getActivityIcon({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getActivityIcon(
        context,
        jPkg,
        jCls,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  Uint8List? getActivityLogo({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getActivityLogo(
        context,
        jPkg,
        jCls,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  Uint8List? getActivityBanner({
    required ComponentName componentName,
    BitmapCompressFormat format = .png,
    int quality = 100,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getActivityBanner(
        context,
        jPkg,
        jCls,
        format.code,
        quality.clamp(0, 100),
      );
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  bool? isDefaultApplicationIcon(Uint8List drawableBytes) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jBytes = JByteArray.of(drawableBytes)..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.isDefaultApplicationIcon(context, jBytes),
      );
    }),
  );

  // --- PackageManager: Install source, permissions & signing ---

  @override
  bool canRequestPackageInstalls() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      return bindings.AndroidPackagePlugin.canRequestPackageInstalls(context);
    }),
  );

  @override
  bool canPackageQuery({
    required String sourcePackageName,
    required String targetPackageName,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jSource = sourcePackageName.toJString()..releasedBy(arena);
      final jTarget = targetPackageName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.canPackageQuery(
        context,
        jSource,
        jTarget,
      );
    }),
  );

  @override
  InstallSourceInfo? getInstallSourceInfo({required String packageName}) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPackageName = packageName.toJString()..releasedBy(arena);
          final jJson = bindings.AndroidPackagePlugin.getInstallSourceInfoJson(
            context,
            jPackageName,
          );
          return _decodeOptionalObject(jJson, InstallSourceInfo.fromJson);
        }),
      );

  @override
  String? getInstallerPackageName({required String packageName}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackageName = packageName.toJString()..releasedBy(arena);
      final jInstaller = bindings.AndroidPackagePlugin.getInstallerPackageName(
        context,
        jPackageName,
      );
      return jInstaller?.toDartString(releaseOriginal: true);
    }),
  );

  @override
  void setInstallerPackageName({
    required String targetPackage,
    String? installerPackageName,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jTarget = targetPackage.toJString()..releasedBy(arena);
        final jInstaller = installerPackageName?.toJString()
          ?..releasedBy(arena);
        bindings.AndroidPackagePlugin.setInstallerPackageName(
          context,
          jTarget,
          jInstaller,
        );
      });
    });
  }

  @override
  CheckPermissionStatus checkPermission({
    required String packageName,
    required String permName,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jPerm = permName.toJString()..releasedBy(arena);
      return CheckPermissionStatus.fromCode(
        bindings.AndroidPackagePlugin.checkPermission(context, jPkg, jPerm),
      );
    }),
  );

  @override
  SignatureCheckResult checkSignatures({
    required String packageName1,
    required String packageName2,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg1 = packageName1.toJString()..releasedBy(arena);
      final jPkg2 = packageName2.toJString()..releasedBy(arena);
      return SignatureCheckResult.fromCode(
        bindings.AndroidPackagePlugin.checkSignatures(context, jPkg1, jPkg2),
      );
    }),
  );

  @override
  bool hasSigningCertificate({
    required String packageName,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jCert = JByteArray.of(certificateBytes)..releasedBy(arena);
      return bindings.AndroidPackagePlugin.hasSigningCertificate(
        context,
        jPkg,
        jCert,
        type.code,
      );
    }),
  );

  @override
  bool hasSigningCertificateByUid({
    required int uid,
    required Uint8List certificateBytes,
    CertificateType type = .rawX509,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jCert = JByteArray.of(certificateBytes)..releasedBy(arena);
      return bindings.AndroidPackagePlugin.hasSigningCertificateByUid(
        context,
        uid,
        jCert,
        type.code,
      );
    }),
  );

  @override
  List<PackageInfo> getPackagesHoldingPermissions({
    required Set<String> permissions,
    PackageInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPerms = _toJStringArray(
        permissions.toList(growable: false),
        arena,
      );
      final jJson =
          bindings.AndroidPackagePlugin.getPackagesHoldingPermissionsJson(
            context,
            jPerms,
            flags?.flags ?? 0,
          );
      return _decodeObjectList(jJson, PackageInfo.fromJson);
    }),
  );

  @override
  List<PermissionGroupInfo> getAllPermissionGroups({
    PermissionGroupInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getAllPermissionGroupsJson(
        context,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, PermissionGroupInfo.fromJson);
    }),
  );

  @override
  PermissionGroupInfo? getPermissionGroupInfo({
    required String groupName,
    PermissionGroupInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jGroup = groupName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getPermissionGroupInfoJson(
        context,
        jGroup,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, PermissionGroupInfo.fromJson);
    }),
  );

  @override
  PermissionInfo? getPermissionInfo({
    required String permName,
    PermissionInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPerm = permName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getPermissionInfoJson(
        context,
        jPerm,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, PermissionInfo.fromJson);
    }),
  );

  @override
  List<PermissionInfo> queryPermissionsByGroup({
    String? permissionGroup,
    PermissionInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jGroup = permissionGroup?.toJString()?..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.queryPermissionsByGroupJson(
        context,
        jGroup,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, PermissionInfo.fromJson);
    }),
  );

  @override
  void removePermission(String permName) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jPerm = permName.toJString()..releasedBy(arena);
        bindings.AndroidPackagePlugin.removePermission(context, jPerm);
      });
    });
  }

  @override
  bool isPermissionRevokedByPolicy({
    required String packageName,
    required String permName,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jPerm = permName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.isPermissionRevokedByPolicy(
        context,
        jPkg,
        jPerm,
      );
    }),
  );

  @override
  String? getBackgroundPermissionOptionLabel() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jLabel = bindings
          .AndroidPackagePlugin.getBackgroundPermissionOptionLabel(context);
      return jLabel?.toDartString(releaseOriginal: true);
    }),
  );

  @override
  List<String>? getWhitelistedRestrictedPermissions({
    required String packageName,
    required WhitelistFlags flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jPerms =
          bindings.AndroidPackagePlugin.getWhitelistedRestrictedPermissions(
            context,
            jPkg,
            flags.flags,
          );
      return jPerms != null ? _fromJStringArray(jPerms) : null;
    }),
  );

  @override
  bool addWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jPerm = permName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.addWhitelistedRestrictedPermission(
        context,
        jPkg,
        jPerm,
        flags.flags,
      );
    }),
  );

  @override
  bool removeWhitelistedRestrictedPermission({
    required String packageName,
    required String permName,
    required WhitelistFlags flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jPerm = permName.toJString()..releasedBy(arena);
      return bindings
          .AndroidPackagePlugin.removeWhitelistedRestrictedPermission(
        context,
        jPkg,
        jPerm,
        flags.flags,
      );
    }),
  );

  @override
  Future<List<ApkChecksum>> requestChecksums({
    required String packageName,
    bool includeSplits = false,
    Set<ChecksumType> required = const <ChecksumType>{},
    List<Uint8List> trustedInstallerCerts = const <Uint8List>[],
    bool trustAll = false,
  }) {
    final completer = Completer<List<ApkChecksum>>();
    final requiredMask = required.fold(0, (acc, type) => acc | type.bit);
    try {
      _runJni(() {
        using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPkg = packageName.toJString()..releasedBy(arena);
          final jCerts = _toJStringArray([
            for (final cert in trustedInstallerCerts) base64Encode(cert),
          ], arena);
          final callback = bindings.ChecksumsCallback.implement(
            bindings.$ChecksumsCallback(
              onSuccess: (jJson) {
                final json = jJson.toDartString(releaseOriginal: true);
                if (!completer.isCompleted) {
                  try {
                    completer.complete(
                      JsonParsing.decodeObjectList(json, ApkChecksum.fromJson),
                    );
                  } on Object catch (e, st) {
                    completer.completeError(e, st);
                  }
                }
              },
              onSuccess$async: true,
              onError: (jErrorType, jMessage) {
                final errorType = jErrorType.toDartString(
                  releaseOriginal: true,
                );
                final message = jMessage?.toDartString(releaseOriginal: true);
                if (!completer.isCompleted) {
                  completer.completeError(
                    _exceptionFromJavaType(errorType, message ?? errorType),
                  );
                }
              },
              onError$async: true,
            ),
          )..releasedBy(arena);
          bindings.AndroidPackagePlugin.requestChecksums(
            context,
            jPkg,
            includeSplits,
            requiredMask,
            jCerts,
            trustAll,
            callback,
          );
        });
      });
    } on Object catch (e, st) {
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }
    return completer.future;
  }

  // --- PackageManager: Components, UIDs, features, modules & properties ---

  @override
  List<String> canonicalToCurrentPackageNames(List<String> packageNames) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jNames = _toJStringArray(packageNames, arena);
          final jResult =
              bindings.AndroidPackagePlugin.canonicalToCurrentPackageNames(
                context,
                jNames,
              );
          return _fromJStringArray(jResult);
        }),
      );

  @override
  List<String> currentToCanonicalPackageNames(List<String> packageNames) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jNames = _toJStringArray(packageNames, arena);
          final jResult =
              bindings.AndroidPackagePlugin.currentToCanonicalPackageNames(
                context,
                jNames,
              );
          return _fromJStringArray(jResult);
        }),
      );

  @override
  String? getNameForUid(int uid) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jName = bindings.AndroidPackagePlugin.getNameForUid(context, uid);
      return jName?.toDartString(releaseOriginal: true);
    }),
  );

  @override
  List<String>? getPackagesForUid(int uid) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPackages = bindings.AndroidPackagePlugin.getPackagesForUid(
        context,
        uid,
      );
      return jPackages != null ? _fromJStringArray(jPackages) : null;
    }),
  );

  @override
  int? getPackageUid({required String packageName, PackageInfoFlags? flags}) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPkg = packageName.toJString()..releasedBy(arena);
          final uid = bindings.AndroidPackagePlugin.getPackageUid(
            context,
            jPkg,
            flags?.flags ?? 0,
          );
          return uid >= 0 ? uid : null;
        }),
      );

  @override
  List<int>? getPackageGids({
    required String packageName,
    PackageInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jGids = bindings.AndroidPackagePlugin.getPackageGids(
        context,
        jPkg,
        flags?.flags ?? 0,
      );
      return jGids != null ? _fromJIntArray(jGids) : null;
    }),
  );

  @override
  int? getTargetSdkVersion(String packageName) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final sdk = bindings.AndroidPackagePlugin.getTargetSdkVersion(
        context,
        jPkg,
      );
      return sdk >= 0 ? sdk : null;
    }),
  );

  @override
  ActivityInfo? getActivityInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getActivityInfoJson(
        context,
        jPkg,
        jCls,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ActivityInfo.fromJson);
    }),
  );

  @override
  ActivityInfo? getReceiverInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getReceiverInfoJson(
        context,
        jPkg,
        jCls,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ActivityInfo.fromJson);
    }),
  );

  @override
  ServiceInfo? getServiceInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getServiceInfoJson(
        context,
        jPkg,
        jCls,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ServiceInfo.fromJson);
    }),
  );

  @override
  ProviderInfo? getProviderInfo({
    required ComponentName componentName,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getProviderInfoJson(
        context,
        jPkg,
        jCls,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ProviderInfo.fromJson);
    }),
  );

  @override
  List<ProviderInfo> queryContentProviders({
    required int uid,
    String? processName,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jProcessName = processName?.toJString()?..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.queryContentProvidersJson(
        context,
        jProcessName,
        uid,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, ProviderInfo.fromJson);
    }),
  );

  @override
  ProviderInfo? resolveContentProvider({
    required String authority,
    ComponentInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jAuthority = authority.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.resolveContentProviderJson(
        context,
        jAuthority,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ProviderInfo.fromJson);
    }),
  );

  @override
  InstrumentationInfo? getInstrumentationInfo({
    required ComponentName componentName,
    InstrumentationInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getInstrumentationInfoJson(
        context,
        jPkg,
        jCls,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, InstrumentationInfo.fromJson);
    }),
  );

  @override
  List<InstrumentationInfo> queryInstrumentation({
    required String targetPackage,
    InstrumentationInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jTarget = targetPackage.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.queryInstrumentationJson(
        context,
        jTarget,
        flags?.flags ?? 0,
      );
      return _decodeObjectList(jJson, InstrumentationInfo.fromJson);
    }),
  );

  @override
  List<FeatureInfo> getSystemAvailableFeatures() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson =
          bindings.AndroidPackagePlugin.getSystemAvailableFeaturesJson(context);
      return _decodeObjectList(jJson, FeatureInfo.fromJson);
    }),
  );

  @override
  List<String> getSystemSharedLibraryNames() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jNames = bindings.AndroidPackagePlugin.getSystemSharedLibraryNames(
        context,
      );
      return _fromJStringArray(jNames);
    }),
  );

  @override
  bool hasSystemFeature({required String featureName, int? version}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jFeature = featureName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.hasSystemFeature(
        context,
        jFeature,
        version != null,
        version ?? 0,
      );
    }),
  );

  @override
  bool isSafeMode() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      return bindings.AndroidPackagePlugin.isSafeMode(context);
    }),
  );

  @override
  bool? isDeviceUpgrading() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.isDeviceUpgrading(context),
      );
    }),
  );

  @override
  bool? isInstantApp({String? packageName}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName?.toJString()?..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.isInstantApp(context, jPkg),
      );
    }),
  );

  @override
  bool? isPackageSuspended({String? packageName}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName?.toJString()?..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.isPackageSuspended(context, jPkg),
      );
    }),
  );

  @override
  bool? isAutoRevokeWhitelisted({String? packageName}) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName?.toJString()?..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.isAutoRevokeWhitelisted(context, jPkg),
      );
    }),
  );

  @override
  bool? setAutoRevokeWhitelisted({
    required String packageName,
    required bool whitelisted,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.setAutoRevokeWhitelisted(
          context,
          jPkg,
          whitelisted,
        ),
      );
    }),
  );

  @override
  ChangedPackages? getChangedPackages(int sequenceNumber) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getChangedPackagesJson(
        context,
        sequenceNumber,
      );
      return _decodeOptionalObject(jJson, ChangedPackages.fromJson);
    }),
  );

  @override
  List<ModuleInfo>? getInstalledModules({InstalledModulesFlags? flags}) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jJson = bindings.AndroidPackagePlugin.getInstalledModulesJson(
            context,
            flags?.flags ?? 0,
          );
          return _decodeOptionalObjectList(jJson, ModuleInfo.fromJson);
        }),
      );

  @override
  ModuleInfo? getModuleInfo({
    required String packageName,
    ModuleInfoFlags? flags,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getModuleInfoJson(
        context,
        jPkg,
        flags?.flags ?? 0,
      );
      return _decodeOptionalObject(jJson, ModuleInfo.fromJson);
    }),
  );

  @override
  PackageProperty? getProperty({
    required String propertyName,
    required String packageName,
  }) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jProp = propertyName.toJString()..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      final jJson = bindings.AndroidPackagePlugin.getPropertyJson(
        context,
        jProp,
        jPkg,
      );
      return _decodeOptionalObject(jJson, PackageProperty.fromJson);
    }),
  );

  @override
  List<PackageProperty>? queryActivityProperty(String propertyName) =>
      _queryPropertyList(
        propertyName,
        bindings.AndroidPackagePlugin.queryActivityPropertyJson,
      );

  @override
  List<PackageProperty>? queryApplicationProperty(String propertyName) =>
      _queryPropertyList(
        propertyName,
        bindings.AndroidPackagePlugin.queryApplicationPropertyJson,
      );

  @override
  List<PackageProperty>? queryProviderProperty(String propertyName) =>
      _queryPropertyList(
        propertyName,
        bindings.AndroidPackagePlugin.queryProviderPropertyJson,
      );

  @override
  List<PackageProperty>? queryReceiverProperty(String propertyName) =>
      _queryPropertyList(
        propertyName,
        bindings.AndroidPackagePlugin.queryReceiverPropertyJson,
      );

  @override
  List<PackageProperty>? queryServiceProperty(String propertyName) =>
      _queryPropertyList(
        propertyName,
        bindings.AndroidPackagePlugin.queryServicePropertyJson,
      );

  @override
  bool? getSyntheticAppDetailsActivityEnabled(String packageName) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      return _decodeTriState(
        bindings.AndroidPackagePlugin.getSyntheticAppDetailsActivityEnabled(
          context,
          jPkg,
        ),
      );
    }),
  );

  @override
  List<String>? getMimeGroup(String mimeGroup) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jGroup = mimeGroup.toJString()..releasedBy(arena);
      final jTypes = bindings.AndroidPackagePlugin.getMimeGroup(
        context,
        jGroup,
      );
      return jTypes != null ? _fromJStringArray(jTypes) : null;
    }),
  );

  @override
  void setMimeGroup({
    required String mimeGroup,
    required Set<String> mimeTypes,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jGroup = mimeGroup.toJString()..releasedBy(arena);
        final jTypes = _toJStringArray(
          mimeTypes.toList(growable: false),
          arena,
        );
        bindings.AndroidPackagePlugin.setMimeGroup(context, jGroup, jTypes);
      });
    });
  }

  @override
  Uint8List? getInstantAppCookie() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jBytes = bindings.AndroidPackagePlugin.getInstantAppCookie(context);
      return jBytes != null ? _fromJByteArray(jBytes) : null;
    }),
  );

  @override
  int? getInstantAppCookieMaxBytes() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final maxBytes =
          bindings.AndroidPackagePlugin.getInstantAppCookieMaxBytes(context);
      return maxBytes >= 0 ? maxBytes : null;
    }),
  );

  @override
  void clearInstantAppCookie() {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        bindings.AndroidPackagePlugin.clearInstantAppCookie(context);
      });
    });
  }

  @override
  void updateInstantAppCookie(Uint8List? cookie) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jCookie = cookie != null
            ? (JByteArray.of(cookie)..releasedBy(arena))
            : null;
        bindings.AndroidPackagePlugin.updateInstantAppCookie(context, jCookie);
      });
    });
  }

  @override
  Map<String, Object?>? getSuspendedPackageAppExtras() => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jJson = bindings
          .AndroidPackagePlugin.getSuspendedPackageAppExtrasJson(context);
      if (jJson == null) return null;
      return JsonParsing.decodeObject(
        jJson.toDartString(releaseOriginal: true),
      );
    }),
  );

  // --- PackageManager: Enabled settings, launching & verification ---

  @override
  ComponentEnabledState? getApplicationEnabledSetting(String packageName) =>
      _runJni(
        () => using((arena) {
          final context = androidApplicationContext..releasedBy(arena);
          final jPkg = packageName.toJString()..releasedBy(arena);
          return ComponentEnabledState.fromCode(
            bindings.AndroidPackagePlugin.getApplicationEnabledSetting(
              context,
              jPkg,
            ),
          );
        }),
      );

  @override
  void setApplicationEnabledSetting({
    required String packageName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jPkg = packageName.toJString()..releasedBy(arena);
        bindings.AndroidPackagePlugin.setApplicationEnabledSetting(
          context,
          jPkg,
          newState.code,
          flags?.flags ?? 0,
        );
      });
    });
  }

  @override
  ComponentEnabledState? getComponentEnabledSetting(
    ComponentName componentName,
  ) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = componentName.packageName.toJString()..releasedBy(arena);
      final jCls = componentName.className.toJString()..releasedBy(arena);
      return ComponentEnabledState.fromCode(
        bindings.AndroidPackagePlugin.getComponentEnabledSetting(
          context,
          jPkg,
          jCls,
        ),
      );
    }),
  );

  @override
  void setComponentEnabledSetting({
    required ComponentName componentName,
    required ComponentEnabledState newState,
    EnabledFlags? flags,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jPkg = componentName.packageName.toJString()..releasedBy(arena);
        final jCls = componentName.className.toJString()..releasedBy(arena);
        bindings.AndroidPackagePlugin.setComponentEnabledSetting(
          context,
          jPkg,
          jCls,
          newState.code,
          flags?.flags ?? 0,
        );
      });
    });
  }

  @override
  void setApplicationCategoryHint({
    required String packageName,
    required int categoryHint,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        final jPkg = packageName.toJString()..releasedBy(arena);
        bindings.AndroidPackagePlugin.setApplicationCategoryHint(
          context,
          jPkg,
          categoryHint,
        );
      });
    });
  }

  @override
  void verifyPendingInstall({
    required int id,
    required VerificationCode verificationCode,
  }) {
    _runJni(() {
      using((arena) {
        final context = androidApplicationContext..releasedBy(arena);
        bindings.AndroidPackagePlugin.verifyPendingInstall(
          context,
          id,
          verificationCode.code,
        );
      });
    });
  }

  @override
  bool openApp(String packageName) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.openApp(context, jPkg);
    }),
  );

  @override
  bool launchLeanback(String packageName) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jPkg = packageName.toJString()..releasedBy(arena);
      return bindings.AndroidPackagePlugin.launchLeanback(context, jPkg);
    }),
  );

  // --- Internal JNI helpers ---

  List<PackageProperty>? _queryPropertyList(
    String propertyName,
    JString? Function(JObject context, JString propertyName) query,
  ) => _runJni(
    () => using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final jProp = propertyName.toJString()..releasedBy(arena);
      final jJson = query(context, jProp);
      return _decodeOptionalObjectList(jJson, PackageProperty.fromJson);
    }),
  );

  static T? _decodeOptionalObject<T>(
    JString? jJson,
    T Function(Map<String, Object?> map) fromJson,
  ) {
    if (jJson == null) return null;
    final json = jJson.toDartString(releaseOriginal: true);
    return fromJson(JsonParsing.decodeObject(json));
  }

  static List<T> _decodeObjectList<T>(
    JString jJson,
    T Function(Map<String, Object?> map) fromJson,
  ) {
    final json = jJson.toDartString(releaseOriginal: true);
    return JsonParsing.decodeObjectList(json, fromJson);
  }

  static List<T>? _decodeOptionalObjectList<T>(
    JString? jJson,
    T Function(Map<String, Object?> map) fromJson,
  ) {
    if (jJson == null) return null;
    return _decodeObjectList(jJson, fromJson);
  }

  static JArray<JString> _toJStringArray(List<String> values, Arena arena) {
    final jStrings = <JString>[
      for (final value in values) value.toJString()..releasedBy(arena),
    ];
    return JArray.of(JString.type, jStrings)..releasedBy(arena);
  }

  static List<String> _fromJStringArray(JArray<JString> array) {
    final result = <String>[];
    try {
      final length = array.length;
      for (var i = 0; i < length; i++) {
        result.add(array[i].toDartString(releaseOriginal: true));
      }
    } finally {
      array.release();
    }
    return List.unmodifiable(result);
  }

  static Uint8List _fromJByteArray(JByteArray array) {
    try {
      final length = array.length;
      if (length == 0) return Uint8List(0);
      final signed = array.getRange(0, length);
      return Uint8List.fromList(
        signed.buffer.asUint8List(signed.offsetInBytes, signed.lengthInBytes),
      );
    } finally {
      array.release();
    }
  }

  static List<int> _fromJIntArray(JIntArray array) {
    try {
      final length = array.length;
      if (length == 0) return const <int>[];
      return List.unmodifiable(array.getRange(0, length));
    } finally {
      array.release();
    }
  }

  static bool? _decodeTriState(int value) => switch (value) {
    0 => false,
    1 => true,
    _ => null,
  };

  static R _runJni<R extends Object?>(R Function() action) {
    try {
      return action();
    } on JThrowable catch (e) {
      throw _translateThrowable(e);
    }
  }

  static AndroidPackageException _translateThrowable(JThrowable throwable) {
    final message = throwable.message;
    final stackTrace = throwable.javaStackTrace;
    throwable.release();
    if (stackTrace.contains(r"PackageManager$NameNotFoundException")) {
      return PackageNameNotFoundException(message);
    }
    if (stackTrace.contains("java.lang.SecurityException")) {
      return PackageSecurityException(message);
    }
    if (stackTrace.contains("java.lang.UnsupportedOperationException")) {
      return PackageUnsupportedApiException(message);
    }
    return AndroidPackageException(message);
  }

  static AndroidPackageException _exceptionFromJavaType(
    String errorType,
    String message,
  ) {
    if (errorType.contains("NameNotFoundException")) {
      return PackageNameNotFoundException(message);
    }
    if (errorType.contains("SecurityException")) {
      return PackageSecurityException(message);
    }
    if (errorType.contains("UnsupportedOperationException")) {
      return PackageUnsupportedApiException(message);
    }
    return AndroidPackageException(message, javaExceptionType: errorType);
  }
}
