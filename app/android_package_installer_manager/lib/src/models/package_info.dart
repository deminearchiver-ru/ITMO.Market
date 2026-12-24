import 'package:flutter/foundation.dart';

import 'activity_info.dart';
import 'application_info.dart';
import 'enums.dart';
import 'feature_info.dart';
import 'instrumentation_info.dart';
import 'json_parsing.dart';
import 'permission_info.dart';
import 'provider_info.dart';
import 'service_info.dart';
import 'signing_info.dart';

/// Attribution tag declared by a package (`android.content.pm.Attribution`,
/// API 31+).
@immutable
final class PackageAttribution {
  /// Creates a [PackageAttribution].
  const new({required this.label, this.tag});

  /// Parses a [PackageAttribution] from a JSON map.
  factory fromJson(Map<String, Object?> json) => PackageAttribution(
    label: JsonParsing.readInt(json, "label") ?? 0,
    tag: JsonParsing.readString(json, "tag"),
  );

  /// String resource ID describing the attribution.
  final int label;

  /// Attribution tag name.
  final String? tag;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackageAttribution && label == other.label && tag == other.tag;

  @override
  int get hashCode => Object.hash(label, tag);

  @override
  String toString() => "PackageAttribution(tag: $tag, label: $label)";
}

/// Overall information about the contents of an installed or archived Android
/// package (`PackageInfo`).
@immutable
final class PackageInfo {
  /// Creates a [PackageInfo].
  const new({
    this.activities,
    this.applicationInfo,
    this.configPreferences,
    this.featureGroups,
    this.firstInstallTime,
    this.gids,
    required this.installLocation,
    this.instrumentation,
    this.lastUpdateTime,
    this.packageName,
    this.permissions,
    this.providers,
    this.receivers,
    this.reqFeatures,
    this.requestedPermissions,
    this.requestedPermissionFlags,
    this.services,
    this.sharedUserId,
    this.sharedUserLabel,
    this.splitNames,
    this.versionName,
    this.versionCode,
    this.baseRevisionCode,
    this.splitRevisionCodes,
    this.longVersionCode,
    this.signingInfo,
    this.isApex,
    this.attributions,
  });

  /// Parses a [PackageInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final rawAppInfo = JsonParsing.readMap(json, "applicationInfo");
    final rawSigningInfo = JsonParsing.readMap(json, "signingInfo");
    return PackageInfo(
      activities: JsonParsing.readObjectList(
        json,
        "activities",
        ActivityInfo.fromJson,
      ),
      applicationInfo: rawAppInfo != null
          ? ApplicationInfo.fromJson(rawAppInfo)
          : null,
      configPreferences: JsonParsing.readObjectList(
        json,
        "configPreferences",
        ConfigurationInfo.fromJson,
      ),
      featureGroups: JsonParsing.readObjectList(
        json,
        "featureGroups",
        FeatureGroupInfo.fromJson,
      ),
      firstInstallTime: JsonParsing.readInt(json, "firstInstallTime"),
      gids: JsonParsing.readIntList(json, "gids"),
      installLocation: AndroidInstallLocation.fromCode(
        JsonParsing.readInt(json, "installLocation"),
      ),
      instrumentation: JsonParsing.readObjectList(
        json,
        "instrumentation",
        InstrumentationInfo.fromJson,
      ),
      lastUpdateTime: JsonParsing.readInt(json, "lastUpdateTime"),
      packageName: JsonParsing.readString(json, "packageName"),
      permissions: JsonParsing.readObjectList(
        json,
        "permissions",
        PermissionInfo.fromJson,
      ),
      providers: JsonParsing.readObjectList(
        json,
        "providers",
        ProviderInfo.fromJson,
      ),
      receivers: JsonParsing.readObjectList(
        json,
        "receivers",
        ActivityInfo.fromJson,
      ),
      reqFeatures: JsonParsing.readObjectList(
        json,
        "reqFeatures",
        FeatureInfo.fromJson,
      ),
      requestedPermissions: JsonParsing.readStringList(
        json,
        "requestedPermissions",
      ),
      requestedPermissionFlags: JsonParsing.readIntList(
        json,
        "requestedPermissionsFlags",
      ),
      services: JsonParsing.readObjectList(
        json,
        "services",
        ServiceInfo.fromJson,
      ),
      sharedUserId: JsonParsing.readString(json, "sharedUserId"),
      sharedUserLabel: JsonParsing.readInt(json, "sharedUserLabel"),
      splitNames: JsonParsing.readStringList(json, "splitNames"),
      versionName: JsonParsing.readString(json, "versionName"),
      versionCode: JsonParsing.readInt(json, "versionCode"),
      baseRevisionCode: JsonParsing.readInt(json, "baseRevisionCode"),
      splitRevisionCodes: JsonParsing.readIntList(json, "splitRevisionCodes"),
      longVersionCode: JsonParsing.readInt(json, "longVersionCode"),
      signingInfo: rawSigningInfo != null
          ? SigningInfo.fromJson(rawSigningInfo)
          : null,
      isApex: JsonParsing.readBool(json, "isApex"),
      attributions: JsonParsing.readObjectList(
        json,
        "attributions",
        PackageAttribution.fromJson,
      ),
    );
  }

  final List<ActivityInfo>? activities;
  final ApplicationInfo? applicationInfo;
  final List<ConfigurationInfo>? configPreferences;
  final List<FeatureGroupInfo>? featureGroups;
  final int? firstInstallTime;
  final List<int>? gids;
  final AndroidInstallLocation installLocation;
  final List<InstrumentationInfo>? instrumentation;
  final int? lastUpdateTime;
  final String? packageName;
  final List<PermissionInfo>? permissions;
  final List<ProviderInfo>? providers;
  final List<ActivityInfo>? receivers;
  final List<FeatureInfo>? reqFeatures;
  final List<String>? requestedPermissions;
  final List<int>? requestedPermissionFlags;
  final List<ServiceInfo>? services;
  final String? sharedUserId;
  final int? sharedUserLabel;
  final List<String>? splitNames;
  final String? versionName;
  final int? versionCode;

  // API 22+
  final int? baseRevisionCode;
  final List<int>? splitRevisionCodes;

  // API 28+
  final int? longVersionCode;
  final SigningInfo? signingInfo;

  // API 29+
  final bool? isApex;

  // API 31+
  final List<PackageAttribution>? attributions;

  /// Effective version code across Android versions (`longVersionCode` on
  /// API 28+, falling back to `versionCode` on API 24–27).
  int? get effectiveVersionCode => longVersionCode ?? versionCode;

  @override
  String toString() =>
      "PackageInfo("
      "packageName: $packageName, "
      "versionName: $versionName, "
      "versionCode: $effectiveVersionCode"
      ")";
}
