import 'package:app/prototype/models/json_converters.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_build.freezed.dart';
part 'app_build.g.dart';

/// APK build metadata returned by `GET /api/v1/builds/{build_id}` and
/// `GET /api/v1/builds/apps/{app_id}`.
///
/// Mirrors `AppBuildSchema` in `server/src/schemas.py`.
@freezed
abstract class AppBuild with _$AppBuild {
  const factory({
    /// Build UUID.
    required String id,

    /// Parent application UUID.
    required String appId,

    /// Human-readable version string (for example `"3.4.0"`).
    required String versionName,

    /// Monotonic Android integer version code used for update comparisons.
    required int versionCode,

    /// Target ABI identifier (for example `"arm64-v8a"`, `"armeabi-v7a"`, or
    /// `"universal"`).
    required String architecture,

    /// Stored APK file name on the server (wire key `filename`).
    @JsonKey(name: "filename") required String fileName,

    /// APK size in bytes (wire key `size`).
    @JsonKey(name: "size") required int sizeInBytes,

    /// UTC timestamp when the build was uploaded.
    @UtcDateTimeConverter() required DateTime createdAt,
  }) = _AppBuild;

  factory fromJson(Map<String, Object?> json) => _$AppBuildFromJson(json);
}
