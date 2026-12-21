import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_category.freezed.dart';
part 'app_category.g.dart';

/// Category metadata returned by `GET /api/v1/categories/`.
///
/// Mirrors `CategorySchema` in `server/src/schemas.py`.
@freezed
abstract class AppCategory with _$AppCategory {
  const factory({
    required String id,
    required String name,
    required String slug,
    required int appsCount,
  }) = _AppCategory;

  factory fromJson(Map<String, Object?> json) => _$AppCategoryFromJson(json);
}
