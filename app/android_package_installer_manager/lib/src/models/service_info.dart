import 'package:flutter/foundation.dart';

import 'application_info.dart';
import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an Android service (`ServiceInfo`).
@immutable
final class ServiceInfo extends ComponentInfo {
  /// Creates a [ServiceInfo].
  const new({
    this.permission,
    required this.flags,
    this.foregroundServiceType,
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

  /// Parses a [ServiceInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final rawAppInfo = JsonParsing.readMap(json, "applicationInfo");
    return ServiceInfo(
      permission: JsonParsing.readString(json, "permission"),
      flags: JsonParsing.readInt(json, "flags") ?? 0,
      foregroundServiceType: JsonParsing.readInt(json, "foregroundServiceType"),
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

  final String? permission;
  final int flags;
  final int? foregroundServiceType;

  @override
  String toString() =>
      "ServiceInfo(packageName: $packageName, name: $name, exported: $exported)";
}
