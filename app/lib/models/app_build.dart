import 'package:app/models/json_converters.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_build.freezed.dart';
part 'app_build.g.dart';

/// APK build metadata returned by `GET /api/v1/builds/{build_id}` and
/// `GET /api/v1/builds/apps/{app_id}`.
///
/// Mirrors `AppBuildSchema` in `server/src/schemas.py`.
@freezed
@JsonSerializable()
class const AppBuild({
  required final String id,
  required final String appId,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String filename,
  required final int size,
  @UtcDateTimeConverter() required final DateTime createdAt,
}) with _$AppBuild {
  factory fromJson(Map<String, Object?> json) => _$AppBuildFromJson(json);

  Map<String, Object?> toJson() => _$AppBuildToJson(this);
}
