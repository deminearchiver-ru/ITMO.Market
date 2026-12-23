import 'package:app/prototype/models/json_converters.dart';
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
    required String id,
    required String appId,
    required String versionName,
    required int versionCode,
    required String architecture,
    @JsonKey(name: "filename") required String fileName,
    @JsonKey(name: "size") required int sizeInBytes,
    @UtcDateTimeConverter() required DateTime createdAt,
  }) = _AppBuild;

  factory fromJson(Map<String, Object?> json) => _$AppBuildFromJson(json);
}
