import 'package:flutter/foundation.dart';

import 'application_info.dart';
import 'enums.dart';
import 'json_parsing.dart';
import 'package_item_info.dart';

/// Metadata describing an Android activity or broadcast receiver
/// (`ActivityInfo`).
@immutable
final class ActivityInfo extends ComponentInfo {
  /// Creates an [ActivityInfo].
  const new({
    this.theme,
    required this.launchMode,
    required this.documentLaunchMode,
    required this.persistableMode,
    this.maxRecents,
    this.permission,
    this.taskAffinity,
    this.targetActivity,
    this.colorMode = .defaultColor,
    required this.flags,
    this.screenOrientation = .unspecified,
    required this.configChanges,
    this.softInputMode = .unspecified,
    this.softInputModeFlags = 0,
    this.uiOptions,
    this.parentActivityName,
    this.windowLayout,
    this.themeResource,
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

  /// Parses an [ActivityInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final rawAppInfo = JsonParsing.readMap(json, "applicationInfo");
    final rawWindowLayout = JsonParsing.readMap(json, "windowLayout");
    final rawSoftInputMode = JsonParsing.readInt(json, "softInputMode");
    return ActivityInfo(
      theme: JsonParsing.readInt(json, "theme"),
      launchMode: LaunchMode.fromCode(JsonParsing.readInt(json, "launchMode")),
      documentLaunchMode: DocumentLaunchMode.fromCode(
        JsonParsing.readInt(json, "documentLaunchMode"),
      ),
      persistableMode: PersistableMode.fromCode(
        JsonParsing.readInt(json, "persistableMode"),
      ),
      maxRecents: JsonParsing.readInt(json, "maxRecents"),
      permission: JsonParsing.readString(json, "permission"),
      taskAffinity: JsonParsing.readString(json, "taskAffinity"),
      targetActivity: JsonParsing.readString(json, "targetActivity"),
      colorMode: ColorMode.fromCode(JsonParsing.readInt(json, "colorMode")),
      flags: JsonParsing.readInt(json, "flags") ?? 0,
      screenOrientation: ScreenOrientation.fromCode(
        JsonParsing.readInt(json, "screenOrientation"),
      ),
      configChanges: JsonParsing.readInt(json, "configChanges") ?? 0,
      softInputMode: SoftInputState.fromSoftInputMode(rawSoftInputMode),
      softInputModeFlags: rawSoftInputMode ?? 0,
      uiOptions: JsonParsing.readInt(json, "uiOptions"),
      parentActivityName: JsonParsing.readString(json, "parentActivityName"),
      windowLayout: rawWindowLayout != null
          ? WindowLayout.fromJson(rawWindowLayout)
          : null,
      themeResource: JsonParsing.readInt(json, "themeResource"),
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

  final int? theme;
  final LaunchMode launchMode;
  final DocumentLaunchMode documentLaunchMode;
  final PersistableMode persistableMode;
  final int? maxRecents;
  final String? permission;
  final String? taskAffinity;
  final String? targetActivity;
  final ColorMode colorMode;
  final int flags;
  final ScreenOrientation screenOrientation;
  final int configChanges;
  final SoftInputState softInputMode;

  /// Raw Android `ActivityInfo.softInputMode` bitmask (state + adjust flags).
  final int softInputModeFlags;
  final int? uiOptions;
  final String? parentActivityName;
  final WindowLayout? windowLayout;
  final int? themeResource;

  @override
  String toString() =>
      "ActivityInfo(packageName: $packageName, name: $name, exported: $exported)";
}

/// Default window layout configuration for an activity
/// (`ActivityInfo.WindowLayout`).
@immutable
final class WindowLayout {
  /// Creates a [WindowLayout].
  const new({
    this.width,
    this.widthFraction,
    this.height,
    this.heightFraction,
    this.gravity,
    this.minHeight,
    this.minWidth,
  });

  /// Parses a [WindowLayout] from a JSON map.
  factory fromJson(Map<String, Object?> json) => WindowLayout(
    width: JsonParsing.readInt(json, "width"),
    widthFraction: JsonParsing.readDouble(json, "widthFraction"),
    height: JsonParsing.readInt(json, "height"),
    heightFraction: JsonParsing.readDouble(json, "heightFraction"),
    gravity: JsonParsing.readInt(json, "gravity"),
    minHeight: JsonParsing.readInt(json, "minHeight"),
    minWidth: JsonParsing.readInt(json, "minWidth"),
  );

  final int? width;
  final double? widthFraction;
  final int? height;
  final double? heightFraction;
  final int? gravity;
  final int? minHeight;
  final int? minWidth;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WindowLayout &&
          width == other.width &&
          widthFraction == other.widthFraction &&
          height == other.height &&
          heightFraction == other.heightFraction &&
          gravity == other.gravity &&
          minHeight == other.minHeight &&
          minWidth == other.minWidth;

  @override
  int get hashCode => Object.hash(
    width,
    widthFraction,
    height,
    heightFraction,
    gravity,
    minHeight,
    minWidth,
  );
}
