import 'package:flutter/foundation.dart';

import 'application_info.dart';
import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an Android content provider (`ProviderInfo`).
@immutable
final class ProviderInfo extends ComponentInfo {
  /// Creates a [ProviderInfo].
  const new({
    this.authority,
    this.readPermission,
    this.writePermission,
    this.grantUriPermissions = false,
    this.multiProcess = false,
    this.initOrder,
    this.flags,
    this.forceUriPermissions = false,
    super.applicationInfo,
    super.processName,
    super.splitName,
    super.attributionTags,
    super.descriptionRes,
    super.enabled,
    super.exported,
    super.directBootAware,
    super.isEnabled,
    super.iconResource,
    super.logoResource,
    super.bannerResource,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Parses a [ProviderInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final rawAppInfo = JsonParsing.readMap(json, "applicationInfo");
    return ProviderInfo(
      authority: JsonParsing.readString(json, "authority"),
      readPermission: JsonParsing.readString(json, "readPermission"),
      writePermission: JsonParsing.readString(json, "writePermission"),
      grantUriPermissions:
          JsonParsing.readBool(json, "grantUriPermissions") ?? false,
      multiProcess: JsonParsing.readBool(json, "multiprocess") ?? false,
      initOrder: JsonParsing.readInt(json, "initOrder"),
      flags: JsonParsing.readInt(json, "flags"),
      forceUriPermissions:
          JsonParsing.readBool(json, "forceUriPermissions") ?? false,
      applicationInfo: rawAppInfo != null
          ? ApplicationInfo.fromJson(rawAppInfo)
          : null,
      processName: JsonParsing.readString(json, "processName"),
      splitName: JsonParsing.readString(json, "splitName"),
      attributionTags: JsonParsing.readStringList(json, "attributionTags"),
      descriptionRes: JsonParsing.readInt(json, "descriptionRes"),
      enabled: JsonParsing.readBool(json, "enabled") ?? false,
      exported: JsonParsing.readBool(json, "exported") ?? false,
      directBootAware: JsonParsing.readBool(json, "directBootAware"),
      isEnabled: JsonParsing.readBool(json, "isEnabled") ?? false,
      iconResource: JsonParsing.readInt(json, "iconResource"),
      logoResource: JsonParsing.readInt(json, "logoResource"),
      bannerResource: JsonParsing.readInt(json, "bannerResource"),
      name: JsonParsing.readString(json, "name"),
      packageName: JsonParsing.readString(json, "packageName"),
      labelRes: JsonParsing.readInt(json, "labelRes"),
      nonLocalizedLabel: JsonParsing.readString(json, "nonLocalizedLabel"),
      icon: JsonParsing.readInt(json, "icon"),
      banner: JsonParsing.readInt(json, "banner"),
      logo: JsonParsing.readInt(json, "logo"),
      metaData: JsonParsing.readMap(json, "metaData"),
    );
  }

  final String? authority;
  final String? readPermission;
  final String? writePermission;
  final bool grantUriPermissions;
  final bool multiProcess;
  final int? initOrder;
  final int? flags;
  final bool forceUriPermissions;

  @override
  String toString() =>
      "ProviderInfo(packageName: $packageName, authority: $authority)";
}
