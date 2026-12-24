import 'package:flutter/foundation.dart';

import 'installer_models.dart';
import 'json_parsing.dart';

/// Signing certificate history and current signers (`SigningInfo`, API 28+).
@immutable
final class SigningInfo {
  /// Creates a [SigningInfo].
  const new({
    this.signingCertificateHistory,
    this.apkContentsSigners,
    this.hasPastSigningCertificates = false,
    this.hasMultipleSigners = false,
  });

  /// Parses a [SigningInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) => SigningInfo(
    signingCertificateHistory: JsonParsing.readBase64BytesList(
      json,
      "signingCertificateHistory",
    ),
    apkContentsSigners: JsonParsing.readBase64BytesList(
      json,
      "apkContentsSigners",
    ),
    hasPastSigningCertificates:
        JsonParsing.readBool(json, "hasPastSigningCertificates") ?? false,
    hasMultipleSigners:
        JsonParsing.readBool(json, "hasMultipleSigners") ?? false,
  );

  /// Past and current signing certificates in rotation order, if available.
  final List<Uint8List>? signingCertificateHistory;

  /// Certificates that signed the APK contents.
  final List<Uint8List>? apkContentsSigners;

  /// Whether this package has rotated signing keys in the past.
  final bool hasPastSigningCertificates;

  /// Whether the APK is signed by multiple certificates.
  final bool hasMultipleSigners;

  @override
  String toString() =>
      "SigningInfo("
      "signers: ${apkContentsSigners?.length ?? 0}, "
      "hasMultipleSigners: $hasMultipleSigners, "
      "hasPastSigningCertificates: $hasPastSigningCertificates"
      ")";
}

/// Information about how a package was installed (`InstallSourceInfo`, API 30+).
@immutable
final class InstallSourceInfo {
  /// Creates an [InstallSourceInfo].
  const new({
    this.initiatingPackageName,
    this.installingPackageName,
    this.originatingPackageName,
    this.initiatingPackageSigningInfo,
    this.packageSource,
    this.updateOwnerPackageName,
  });

  /// Parses an [InstallSourceInfo] from a JSON map produced by Kotlin.
  factory fromJson(Map<String, Object?> json) {
    final rawSigning = JsonParsing.readMap(
      json,
      "initiatingPackageSigningInfo",
    );
    final rawSource = JsonParsing.readInt(json, "packageSource");
    return InstallSourceInfo(
      initiatingPackageName: JsonParsing.readString(
        json,
        "initiatingPackageName",
      ),
      installingPackageName: JsonParsing.readString(
        json,
        "installingPackageName",
      ),
      originatingPackageName: JsonParsing.readString(
        json,
        "originatingPackageName",
      ),
      initiatingPackageSigningInfo: rawSigning != null
          ? SigningInfo.fromJson(rawSigning)
          : null,
      packageSource: rawSource != null
          ? PackageSource.fromCode(rawSource)
          : null,
      updateOwnerPackageName: JsonParsing.readString(
        json,
        "updateOwnerPackageName",
      ),
    );
  }

  /// Package that requested the installation.
  final String? initiatingPackageName;

  /// Package responsible for installing the package.
  final String? installingPackageName;

  /// Package from which the APK originated, if provided.
  final String? originatingPackageName;

  /// Signing info of [initiatingPackageName], if available.
  final SigningInfo? initiatingPackageSigningInfo;

  /// Package source attribution (Android 13+ / API 33+).
  final PackageSource? packageSource;

  /// Package holding update ownership (Android 14+ / API 34+).
  final String? updateOwnerPackageName;

  @override
  String toString() =>
      "InstallSourceInfo("
      "installing: $installingPackageName, "
      "initiating: $initiatingPackageName, "
      "updateOwner: $updateOwnerPackageName"
      ")";
}
