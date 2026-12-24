import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an Android permission (`PermissionInfo`).
@immutable
final class PermissionInfo extends PackageItemInfo {
  /// Creates a [PermissionInfo].
  const new({
    this.descriptionRes,
    this.flags,
    this.group,
    this.nonLocalizedDescription,
    this.protection,
    this.protectionFlags,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Parses a [PermissionInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => PermissionInfo(
    descriptionRes: JsonParsing.readInt(json, "descriptionRes"),
    flags: JsonParsing.readInt(json, "flags"),
    group: JsonParsing.readString(json, "group"),
    nonLocalizedDescription: JsonParsing.readString(
      json,
      "nonLocalizedDescription",
    ),
    protection: ProtectionLevel.fromCode(
      JsonParsing.readInt(json, "protection"),
    ),
    protectionFlags: JsonParsing.readInt(json, "protectionFlags"),
    name: JsonParsing.readString(json, "name"),
    packageName: JsonParsing.readString(json, "packageName"),
    labelRes: JsonParsing.readInt(json, "labelRes"),
    nonLocalizedLabel: JsonParsing.readString(json, "nonLocalizedLabel"),
    icon: JsonParsing.readInt(json, "icon"),
    banner: JsonParsing.readInt(json, "banner"),
    logo: JsonParsing.readInt(json, "logo"),
    metaData: JsonParsing.readMap(json, "metaData"),
  );

  final int? descriptionRes;
  final int? flags;
  final String? group;
  final String? nonLocalizedDescription;
  final ProtectionLevel? protection;
  final int? protectionFlags;

  @override
  String toString() => "PermissionInfo(name: $name, group: $group)";
}

/// Metadata describing an Android permission group (`PermissionGroupInfo`).
@immutable
final class PermissionGroupInfo extends PackageItemInfo
    implements Comparable<PermissionGroupInfo> {
  /// Creates a [PermissionGroupInfo].
  const new({
    this.descriptionRes,
    this.flags,
    this.priority,
    this.nonLocalizedDescription,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Parses a [PermissionGroupInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => PermissionGroupInfo(
    descriptionRes: JsonParsing.readInt(json, "descriptionRes"),
    flags: JsonParsing.readInt(json, "flags"),
    priority: JsonParsing.readInt(json, "priority"),
    nonLocalizedDescription: JsonParsing.readString(
      json,
      "nonLocalizedDescription",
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

  final int? descriptionRes;
  final int? flags;
  final int? priority;
  final String? nonLocalizedDescription;

  @override
  int compareTo(PermissionGroupInfo other) {
    final p = priority;
    final otherP = other.priority;
    if (p != null) {
      return p.compareTo(otherP ?? 1);
    }
    return otherP != null ? 1 : 0;
  }

  @override
  String toString() => "PermissionGroupInfo(name: $name, priority: $priority)";
}
