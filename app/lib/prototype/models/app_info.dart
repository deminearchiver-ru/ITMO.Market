import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_info.freezed.dart';
part 'app_info.g.dart';

/// Application metadata returned by `GET /api/v1/apps/` and
/// `GET /api/v1/apps/{app_id}`.
///
/// Mirrors `AppSchema` in `server/src/schemas.py`.
@freezed
abstract class AppInfo with _$AppInfo {
  const new _();

  const factory({
    required String id,
    required String name,
    @JsonKey(name: "description_short") required String shortDescription,
    @JsonKey(name: "description_full") required String fullDescription,
    required int ageRating,
    required String categoryId,
    required String developer,
    required String packageName,
  }) = _AppInfo;

  factory fromJson(Map<String, Object?> json) => _$AppInfoFromJson(json);

  /// Display label for [ageRating] (for example `"0+"`, `"12+"`, `"18+"`).
  String get ageRatingLabel => "$ageRating+";
}
