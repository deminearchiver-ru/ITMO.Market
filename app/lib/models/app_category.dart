import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_category.freezed.dart';
part 'app_category.g.dart';

/// Category metadata returned by `GET /api/v1/categories/`.
///
/// Mirrors `CategorySchema` in `server/src/schemas.py`.
@freezed
@JsonSerializable()
class const AppCategory({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
}) with _$AppCategory {
  factory fromJson(Map<String, Object?> json) => _$AppCategoryFromJson(json);

  Map<String, Object?> toJson() => _$AppCategoryToJson(this);
}
