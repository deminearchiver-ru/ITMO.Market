import 'package:flutter/foundation.dart';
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
    /// Application UUID.
    required String id,

    /// Display title of the application.
    required String name,

    /// Short summary displayed in catalog listings (wire key
    /// `description_short`).
    @JsonKey(name: "description_short") required String shortDescription,

    /// Full multi-paragraph application description (wire key
    /// `description_full`).
    @JsonKey(name: "description_full") required String fullDescription,

    /// Minimum recommended age in years (`0..18` on server creation/update).
    required int ageRating,

    /// UUID of the category this application belongs to.
    required String categoryId,

    /// Publisher or developer display name.
    required String developer,

    /// Unique Android application package ID (for example
    /// `"ru.itmo.myitmo"`).
    required String packageName,
  }) = _AppInfo;

  factory fromJson(Map<String, Object?> json) => _$AppInfoFromJson(json);

  /// Display label for [ageRating] (for example `"0+"`, `"12+"`, `"18+"`).
  String get ageRatingLabel => "$ageRating+";
}
