import 'package:flutter/foundation.dart';

import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an Android instrumentation component
/// (`InstrumentationInfo`).
@immutable
final class InstrumentationInfo extends PackageItemInfo {
  /// Creates an [InstrumentationInfo].
  const new({
    this.targetPackage,
    this.sourceDir,
    this.publicSourceDir,
    this.splitSourceDirs,
    this.splitPublicSourceDirs,
    this.dataDir,
    this.handleProfiling = false,
    this.functionalTest = false,
    this.splitNames,
    this.targetProcesses,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Parses an [InstrumentationInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => InstrumentationInfo(
    targetPackage: JsonParsing.readString(json, "targetPackage"),
    sourceDir: JsonParsing.readString(json, "sourceDir"),
    publicSourceDir: JsonParsing.readString(json, "publicSourceDir"),
    splitSourceDirs: JsonParsing.readStringList(json, "splitSourceDirs"),
    splitPublicSourceDirs: JsonParsing.readStringList(
      json,
      "splitPublicSourceDirs",
    ),
    dataDir: JsonParsing.readString(json, "dataDir"),
    handleProfiling: JsonParsing.readBool(json, "handleProfiling") ?? false,
    functionalTest: JsonParsing.readBool(json, "functionalTest") ?? false,
    splitNames: JsonParsing.readStringList(json, "splitNames"),
    targetProcesses: JsonParsing.readString(json, "targetProcesses"),
    name: JsonParsing.readString(json, "name"),
    packageName: JsonParsing.readString(json, "packageName"),
    labelRes: JsonParsing.readInt(json, "labelRes"),
    nonLocalizedLabel: JsonParsing.readString(json, "nonLocalizedLabel"),
    icon: JsonParsing.readInt(json, "icon"),
    banner: JsonParsing.readInt(json, "banner"),
    logo: JsonParsing.readInt(json, "logo"),
    metaData: JsonParsing.readMap(json, "metaData"),
  );

  final String? targetPackage;
  final String? sourceDir;
  final String? publicSourceDir;
  final List<String>? splitSourceDirs;
  final List<String>? splitPublicSourceDirs;
  final String? dataDir;
  final bool handleProfiling;
  final bool functionalTest;
  final List<String>? splitNames;
  final String? targetProcesses;

  @override
  String toString() =>
      "InstrumentationInfo(name: $name, targetPackage: $targetPackage)";
}
