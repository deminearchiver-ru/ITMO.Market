import 'package:flutter/foundation.dart';

import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an installed Android application (`ApplicationInfo`).
@immutable
final class ApplicationInfo extends PackageItemInfo {
  /// Creates an [ApplicationInfo].
  const new({
    this.backupAgentName,
    this.className,
    required this.compatibleWidthLimitDp,
    this.dataDir,
    required this.descriptionRes,
    required this.enabled,
    required this.flags,
    required this.largestWidthLimitDp,
    this.manageSpaceActivityName,
    this.nativeLibraryDir,
    this.permission,
    this.processName,
    this.publicSourceDir,
    required this.requiresSmallestWidthDp,
    this.sharedLibraryFiles,
    this.sourceDir,
    this.splitPublicSourceDirs,
    this.splitSourceDirs,
    required this.targetSdkVersion,
    this.taskAffinity,
    required this.theme,
    required this.uiOptions,
    required this.uid,
    this.deviceProtectedDataDir,
    this.minSdkVersion,
    this.category,
    this.splitNames,
    this.storageUuid,
    this.isVirtualPreload,
    this.appComponentFactory,
    this.isProfileableByShell,
    this.isResourceOverlay,
    this.gwpAsanMode,
    this.compileSdkVersion,
    this.compileSdkVersionCodename,
    this.isProfileable,
    this.memtagMode,
    this.nativeHeapZeroInitialized,
    this.requestRawExternalStorageAccess,
    this.areAttributionsUserVisible,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Parses an [ApplicationInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => ApplicationInfo(
    backupAgentName: JsonParsing.readString(json, "backupAgentName"),
    className: JsonParsing.readString(json, "className"),
    compatibleWidthLimitDp:
        JsonParsing.readInt(json, "compatibleWidthLimitDp") ?? 0,
    dataDir: JsonParsing.readString(json, "dataDir"),
    descriptionRes: JsonParsing.readInt(json, "descriptionRes") ?? 0,
    enabled: JsonParsing.readBool(json, "enabled") ?? false,
    flags: JsonParsing.readInt(json, "flags") ?? 0,
    largestWidthLimitDp: JsonParsing.readInt(json, "largestWidthLimitDp") ?? 0,
    manageSpaceActivityName: JsonParsing.readString(
      json,
      "manageSpaceActivityName",
    ),
    nativeLibraryDir: JsonParsing.readString(json, "nativeLibraryDir"),
    permission: JsonParsing.readString(json, "permission"),
    processName: JsonParsing.readString(json, "processName"),
    publicSourceDir: JsonParsing.readString(json, "publicSourceDir"),
    requiresSmallestWidthDp:
        JsonParsing.readInt(json, "requiresSmallestWidthDp") ?? 0,
    sharedLibraryFiles: JsonParsing.readStringList(json, "sharedLibraryFiles"),
    sourceDir: JsonParsing.readString(json, "sourceDir"),
    splitPublicSourceDirs: JsonParsing.readStringList(
      json,
      "splitPublicSourceDirs",
    ),
    splitSourceDirs: JsonParsing.readStringList(json, "splitSourceDirs"),
    targetSdkVersion: JsonParsing.readInt(json, "targetSdkVersion") ?? 0,
    taskAffinity: JsonParsing.readString(json, "taskAffinity"),
    theme: JsonParsing.readInt(json, "theme") ?? 0,
    uiOptions: JsonParsing.readInt(json, "uiOptions") ?? 0,
    uid: JsonParsing.readInt(json, "uid") ?? 0,
    deviceProtectedDataDir: JsonParsing.readString(
      json,
      "deviceProtectedDataDir",
    ),
    minSdkVersion: JsonParsing.readInt(json, "minSdkVersion"),
    category: JsonParsing.readInt(json, "category"),
    splitNames: JsonParsing.readStringList(json, "splitNames"),
    storageUuid: JsonParsing.readString(json, "storageUuid"),
    isVirtualPreload: JsonParsing.readBool(json, "isVirtualPreload"),
    appComponentFactory: JsonParsing.readString(json, "appComponentFactory"),
    isProfileableByShell: JsonParsing.readBool(json, "isProfileableByShell"),
    isResourceOverlay: JsonParsing.readBool(json, "isResourceOverlay"),
    gwpAsanMode: JsonParsing.readInt(json, "gwpAsanMode"),
    compileSdkVersion: JsonParsing.readInt(json, "compileSdkVersion"),
    compileSdkVersionCodename: JsonParsing.readString(
      json,
      "compileSdkVersionCodename",
    ),
    isProfileable: JsonParsing.readBool(json, "isProfileable"),
    memtagMode: JsonParsing.readInt(json, "memtagMode"),
    nativeHeapZeroInitialized: JsonParsing.readInt(
      json,
      "nativeHeapZeroInitialized",
    ),
    requestRawExternalStorageAccess: JsonParsing.readInt(
      json,
      "requestRawExternalStorageAccess",
    ),
    areAttributionsUserVisible: JsonParsing.readBool(
      json,
      "areAttributionsUserVisible",
    ),
    name: JsonParsing.readString(json, "name"),
    packageName: JsonParsing.readString(json, "packageName"),
    labelRes: JsonParsing.readInt(json, "labelRes"),
    nonLocalizedLabel: JsonParsing.readString(json, "nonLocalizedLabel"),
    icon: JsonParsing.readInt(json, "icon"),
    banner: JsonParsing.readInt(json, "banner"),
    logo: JsonParsing.readInt(json, "logo"),
    metaData: JsonParsing.readMap(json, "metaData"),
  );

  final String? backupAgentName;
  final String? className;
  final int compatibleWidthLimitDp;
  final String? dataDir;
  final int descriptionRes;
  final bool enabled;
  final int flags;
  final int largestWidthLimitDp;
  final String? manageSpaceActivityName;
  final String? nativeLibraryDir;
  final String? permission;
  final String? processName;
  final String? publicSourceDir;
  final int requiresSmallestWidthDp;
  final List<String>? sharedLibraryFiles;
  final String? sourceDir;
  final List<String>? splitPublicSourceDirs;
  final List<String>? splitSourceDirs;
  final int targetSdkVersion;
  final String? taskAffinity;
  final int theme;
  final int uiOptions;
  final int uid;

  // API 24+
  final String? deviceProtectedDataDir;
  final int? minSdkVersion;

  // API 26+
  final int? category;
  final List<String>? splitNames;
  final String? storageUuid;

  // API 27+
  final bool? isVirtualPreload;

  // API 28+
  final String? appComponentFactory;

  // API 29+
  final bool? isProfileableByShell;
  final bool? isResourceOverlay;

  // API 30+
  final int? gwpAsanMode;

  // API 31+
  final int? compileSdkVersion;
  final String? compileSdkVersionCodename;
  final bool? isProfileable;
  final int? memtagMode;
  final int? nativeHeapZeroInitialized;
  final int? requestRawExternalStorageAccess;
  final bool? areAttributionsUserVisible;

  /// Whether `ApplicationInfo.FLAG_SYSTEM` (`0x1`) is set.
  bool get isSystemApp => (flags & 0x1) != 0;

  /// Whether `ApplicationInfo.FLAG_UPDATED_SYSTEM_APP` (`0x80`) is set.
  bool get isUpdatedSystemApp => (flags & 0x80) != 0;

  @override
  String toString() =>
      "ApplicationInfo(packageName: $packageName, uid: $uid, enabled: $enabled)";
}
