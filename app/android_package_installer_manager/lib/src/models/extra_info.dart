import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'json_parsing.dart';

/// Packages changed since a given sequence number (`ChangedPackages`, API 26+).
@immutable
final class ChangedPackages {
  /// Creates a [ChangedPackages].
  const new({required this.sequenceNumber, required this.packageNames});

  /// Parses a [ChangedPackages] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => ChangedPackages(
    sequenceNumber: JsonParsing.readInt(json, "sequenceNumber") ?? 0,
    packageNames:
        JsonParsing.readStringList(json, "packageNames") ?? const <String>[],
  );

  /// Current system change sequence number.
  final int sequenceNumber;

  /// Package names added, updated, or removed since the requested sequence.
  final List<String> packageNames;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChangedPackages &&
          sequenceNumber == other.sequenceNumber &&
          listEquals(packageNames, other.packageNames);

  @override
  int get hashCode => Object.hash(sequenceNumber, Object.hashAll(packageNames));

  @override
  String toString() =>
      "ChangedPackages(sequenceNumber: $sequenceNumber, count: ${packageNames.length})";
}

/// Information about an Android Mainline module (`ModuleInfo`, API 29+).
@immutable
final class ModuleInfo {
  /// Creates a [ModuleInfo].
  const new({required this.isHidden, this.name, this.packageName});

  /// Parses a [ModuleInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => ModuleInfo(
    isHidden: JsonParsing.readBool(json, "isHidden") ?? false,
    name: JsonParsing.readString(json, "name"),
    packageName: JsonParsing.readString(json, "packageName"),
  );

  final bool isHidden;
  final String? name;
  final String? packageName;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModuleInfo &&
          isHidden == other.isHidden &&
          name == other.name &&
          packageName == other.packageName;

  @override
  int get hashCode => Object.hash(isHidden, name, packageName);

  @override
  String toString() =>
      "ModuleInfo(packageName: $packageName, name: $name, isHidden: $isHidden)";
}

/// Discriminant for a `PackageManager.Property` value (API 31+).
enum PackagePropertyType {
  boolean,
  float,
  integer,
  resourceId,
  string,
  unknown;

  static PackagePropertyType fromName(String? raw) => switch (raw) {
    "boolean" => .boolean,
    "float" => .float,
    "integer" => .integer,
    "resourceId" => .resourceId,
    "string" => .string,
    _ => .unknown,
  };
}

/// Manifest `<property>` entry (`PackageManager.Property`, API 31+).
@immutable
final class PackageProperty {
  /// Creates a [PackageProperty].
  const new({
    required this.name,
    required this.packageName,
    this.className,
    required this.valueType,
    this.value,
  });

  /// Parses a [PackageProperty] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => PackageProperty(
    name: JsonParsing.readString(json, "name") ?? "",
    packageName: JsonParsing.readString(json, "packageName") ?? "",
    className: JsonParsing.readString(json, "className"),
    valueType: PackagePropertyType.fromName(
      JsonParsing.readString(json, "valueType"),
    ),
    value: json["value"],
  );

  final String name;
  final String packageName;
  final String? className;
  final PackagePropertyType valueType;
  final Object? value;

  bool? get booleanValue => switch (value) {
    final bool v when valueType == .boolean => v,
    _ => null,
  };

  double? get floatValue => switch (value) {
    final num v when valueType == .float => v.toDouble(),
    _ => null,
  };

  int? get integerValue => switch (value) {
    final num v when valueType == .integer => v.toInt(),
    _ => null,
  };

  int? get resourceIdValue => switch (value) {
    final num v when valueType == .resourceId => v.toInt(),
    _ => null,
  };

  String? get stringValue => switch (value) {
    final String v when valueType == .string => v,
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackageProperty &&
          name == other.name &&
          packageName == other.packageName &&
          className == other.className &&
          valueType == other.valueType &&
          value == other.value;

  @override
  int get hashCode =>
      Object.hash(name, packageName, className, valueType, value);

  @override
  String toString() =>
      "PackageProperty(packageName: $packageName, name: $name, value: $value)";
}

/// Encoded public key extracted from an installer certificate.
@immutable
final class PublicKeyInfo {
  /// Creates a [PublicKeyInfo].
  const new({this.algorithm, this.encoded, this.format});

  /// Parses a [PublicKeyInfo] from a JSON map.
  factory fromJson(Map<String, Object?> json) => PublicKeyInfo(
    algorithm: JsonParsing.readString(json, "algorithm"),
    encoded: JsonParsing.readBase64Bytes(json, "encoded"),
    format: JsonParsing.readString(json, "format"),
  );

  final String? algorithm;
  final Uint8List? encoded;
  final String? format;
}

/// Installer certificate metadata accompanying an [ApkChecksum].
@immutable
final class CertificateInfo {
  /// Creates a [CertificateInfo].
  const new({this.type, this.encoded, this.publicKey});

  /// Parses a [CertificateInfo] from a JSON map.
  factory fromJson(Map<String, Object?> json) {
    final rawKey = JsonParsing.readMap(json, "publicKey");
    return CertificateInfo(
      type: JsonParsing.readString(json, "type"),
      encoded: JsonParsing.readBase64Bytes(json, "encoded"),
      publicKey: rawKey != null ? PublicKeyInfo.fromJson(rawKey) : null,
    );
  }

  final String? type;
  final Uint8List? encoded;
  final PublicKeyInfo? publicKey;
}

/// Checksum returned by `PackageManager.requestChecksums` (`ApkChecksum`,
/// API 31+).
@immutable
final class ApkChecksum {
  /// Creates an [ApkChecksum].
  const new({
    required this.typeCode,
    this.checksumType,
    required this.value,
    this.splitName,
    this.installerPackageName,
    this.installerCertificate,
  });

  /// Parses an [ApkChecksum] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final typeCode = JsonParsing.readInt(json, "type") ?? 0;
    final rawCert = JsonParsing.readMap(json, "installerCertificate");
    return ApkChecksum(
      typeCode: typeCode,
      checksumType: ChecksumType.fromBit(typeCode),
      value: JsonParsing.readBase64Bytes(json, "value") ?? Uint8List(0),
      splitName: JsonParsing.readString(json, "splitName"),
      installerPackageName: JsonParsing.readString(
        json,
        "installerPackageName",
      ),
      installerCertificate: rawCert != null
          ? CertificateInfo.fromJson(rawCert)
          : null,
    );
  }

  /// Raw Android `Checksum.TYPE_*` bit code.
  final int typeCode;

  /// Mapped [ChecksumType], or `null` if unknown.
  final ChecksumType? checksumType;

  /// Raw checksum digest bytes.
  final Uint8List value;

  /// Split name, or `null` for the base APK.
  final String? splitName;

  /// Package name of the installer that supplied the checksum, if any.
  final String? installerPackageName;

  /// Certificate of the installer that supplied the checksum, if any.
  final CertificateInfo? installerCertificate;

  @override
  String toString() =>
      "ApkChecksum(typeCode: $typeCode, splitName: $splitName, bytes: ${value.length})";
}
