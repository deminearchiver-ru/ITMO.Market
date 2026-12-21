import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_info.freezed.dart';
part 'app_info.g.dart';

/// Application metadata returned by `GET /api/v1/apps/` and
/// `GET /api/v1/apps/{app_id}`.
///
/// Mirrors `AppSchema` in `server/src/schemas.py`.
@freezed
@JsonSerializable()
class const AppInfo({
  required final String id,
  required final String name,
  required final String descriptionShort,
  required final String descriptionFull,
  required final int ageRating,
  required final String categoryId,
  required final String developer,
  required final String packageName,
}) with _$AppInfo {
  factory fromJson(Map<String, Object?> json) => _$AppInfoFromJson(json);

  Map<String, Object?> toJson() => _$AppInfoToJson(this);

  /// Display label for [ageRating] (for example `"0+"`, `"12+"`, `"18+"`).
  String get ageRatingLabel => "$ageRating+";
}
