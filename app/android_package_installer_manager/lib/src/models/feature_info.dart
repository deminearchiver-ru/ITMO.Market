import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'json_parsing.dart';

/// Metadata describing an Android device or package feature (`FeatureInfo`).
@immutable
final class FeatureInfo {
  /// Creates a [FeatureInfo].
  const new({
    this.name,
    this.version,
    this.reqGlEsVersion,
    this.flags,
    this.glEsVersion,
  });

  /// Parses a [FeatureInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => FeatureInfo(
    name: JsonParsing.readString(json, "name"),
    version: JsonParsing.readInt(json, "version"),
    reqGlEsVersion: JsonParsing.readInt(json, "reqGlEsVersion"),
    flags: JsonParsing.readInt(json, "flags"),
    glEsVersion: JsonParsing.readString(json, "glEsVersion"),
  );

  final String? name;
  final int? version;
  final int? reqGlEsVersion;
  final int? flags;
  final String? glEsVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureInfo &&
          name == other.name &&
          version == other.version &&
          reqGlEsVersion == other.reqGlEsVersion &&
          flags == other.flags &&
          glEsVersion == other.glEsVersion;

  @override
  int get hashCode =>
      Object.hash(name, version, reqGlEsVersion, flags, glEsVersion);

  @override
  String toString() => "FeatureInfo(name: $name, version: $version)";
}

/// Group of features declared in an Android manifest (`FeatureGroupInfo`).
@immutable
final class FeatureGroupInfo {
  /// Creates a [FeatureGroupInfo].
  const new(this.features);

  /// Parses a [FeatureGroupInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => FeatureGroupInfo(
    JsonParsing.readObjectList(json, "features", FeatureInfo.fromJson) ??
        const <FeatureInfo>[],
  );

  final List<FeatureInfo> features;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureGroupInfo && listEquals(features, other.features);

  @override
  int get hashCode => Object.hashAll(features);
}

/// Hardware configuration preferences declared by an application
/// (`ConfigurationInfo`).
@immutable
final class ConfigurationInfo {
  /// Creates a [ConfigurationInfo].
  const new({
    required this.glEsVersion,
    this.reqGlEsVersion,
    this.reqInputFeatures,
    required this.reqKeyboardType,
    required this.reqNavigation,
    required this.reqTouchScreen,
  });

  /// Parses a [ConfigurationInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => ConfigurationInfo(
    glEsVersion: JsonParsing.readString(json, "glEsVersion") ?? "0.0",
    reqGlEsVersion: JsonParsing.readInt(json, "reqGlEsVersion"),
    reqInputFeatures: _parseInputFeatures(
      JsonParsing.readInt(json, "reqInputFeatures"),
    ),
    reqKeyboardType: PreferredKeyboardType.fromCode(
      JsonParsing.readInt(json, "reqKeyboardType"),
    ),
    reqNavigation: NavigationAvailability.fromCode(
      JsonParsing.readInt(json, "reqNavigation"),
    ),
    reqTouchScreen: ConfigTouchScreen.fromCode(
      JsonParsing.readInt(json, "reqTouchScreen"),
    ),
  );

  final String glEsVersion;
  final int? reqGlEsVersion;
  final Set<ConfigInputFeatures>? reqInputFeatures;
  final PreferredKeyboardType reqKeyboardType;
  final NavigationAvailability reqNavigation;
  final ConfigTouchScreen reqTouchScreen;

  static Set<ConfigInputFeatures>? _parseInputFeatures(int? bits) {
    if (bits == null) return null;
    return Set.unmodifiable({
      if ((bits & 0x00000001) != 0) ConfigInputFeatures.hardKeyboard,
      if ((bits & 0x00000002) != 0) ConfigInputFeatures.fiveWayNav,
    });
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConfigurationInfo &&
          glEsVersion == other.glEsVersion &&
          reqGlEsVersion == other.reqGlEsVersion &&
          setEquals(reqInputFeatures, other.reqInputFeatures) &&
          reqKeyboardType == other.reqKeyboardType &&
          reqNavigation == other.reqNavigation &&
          reqTouchScreen == other.reqTouchScreen;

  @override
  int get hashCode => Object.hash(
    glEsVersion,
    reqGlEsVersion,
    reqInputFeatures != null ? Object.hashAllUnordered(reqInputFeatures!) : 0,
    reqKeyboardType,
    reqNavigation,
    reqTouchScreen,
  );
}
