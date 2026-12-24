import 'package:flutter/foundation.dart';

import 'application_info.dart';
import 'json_parsing.dart';

/// Base metadata shared across Android `PackageItemInfo` subclasses.
@immutable
base class PackageItemInfo {
  /// Creates a [PackageItemInfo].
  const new({
    this.name,
    this.packageName,
    this.labelRes,
    this.nonLocalizedLabel,
    this.icon,
    this.banner,
    this.logo,
    this.metaData,
  });

  /// Parses [PackageItemInfo] fields from a JSON map.
  factory fromJson(Map<String, Object?> json) => PackageItemInfo(
    name: JsonParsing.readString(json, "name"),
    packageName: JsonParsing.readString(json, "packageName"),
    labelRes: JsonParsing.readInt(json, "labelRes"),
    nonLocalizedLabel: JsonParsing.readString(json, "nonLocalizedLabel"),
    icon: JsonParsing.readInt(json, "icon"),
    banner: JsonParsing.readInt(json, "banner"),
    logo: JsonParsing.readInt(json, "logo"),
    metaData: JsonParsing.readMap(json, "metaData"),
  );

  /// Public name of this item.
  final String? name;

  /// Name of the package this item lives in.
  final String? packageName;

  /// String resource ID for the item's label.
  final int? labelRes;

  /// Explicitly provided non-localized label text, if any.
  final String? nonLocalizedLabel;

  /// Drawable resource ID for the item's icon.
  final int? icon;

  /// Drawable resource ID for the item's TV banner.
  final int? banner;

  /// Drawable resource ID for the item's logo.
  final int? logo;

  /// Decoded Android `<meta-data>` bundle entries, when `PMFlag.getMetaData`
  /// was requested.
  final Map<String, Object?>? metaData;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is PackageItemInfo &&
          name == other.name &&
          packageName == other.packageName &&
          labelRes == other.labelRes &&
          nonLocalizedLabel == other.nonLocalizedLabel &&
          icon == other.icon &&
          banner == other.banner &&
          logo == other.logo &&
          mapEquals(metaData, other.metaData);

  @override
  int get hashCode => Object.hash(
    runtimeType,
    name,
    packageName,
    labelRes,
    nonLocalizedLabel,
    icon,
    banner,
    logo,
  );
}

/// Base metadata shared across Android `ComponentInfo` subclasses
/// (`ActivityInfo`, `ServiceInfo`, `ProviderInfo`).
@immutable
base class ComponentInfo extends PackageItemInfo {
  /// Creates a [ComponentInfo].
  const new({
    this.applicationInfo,
    this.processName,
    this.splitName,
    this.attributionTags,
    this.descriptionRes,
    this.enabled = false,
    this.exported = false,
    this.directBootAware,
    this.isEnabled = false,
    this.iconResource,
    this.logoResource,
    this.bannerResource,
    super.name,
    super.packageName,
    super.labelRes,
    super.nonLocalizedLabel,
    super.icon,
    super.banner,
    super.logo,
    super.metaData,
  });

  /// Owning application metadata, if available.
  final ApplicationInfo? applicationInfo;

  /// Process name in which this component runs.
  final String? processName;

  /// Split APK name containing this component (API 26+).
  final String? splitName;

  /// Attribution tags declared for this component (API 31+).
  final List<String>? attributionTags;

  /// String resource ID for this component's description.
  final int? descriptionRes;

  /// Manifest `android:enabled` attribute.
  final bool enabled;

  /// Manifest `android:exported` attribute.
  final bool exported;

  /// Whether this component is direct-boot aware (API 24+).
  final bool? directBootAware;

  /// Effective enabled state combining component and application flags.
  final bool isEnabled;

  /// Resolved icon resource ID.
  final int? iconResource;

  /// Resolved logo resource ID.
  final int? logoResource;

  /// Resolved banner resource ID.
  final int? bannerResource;
}
