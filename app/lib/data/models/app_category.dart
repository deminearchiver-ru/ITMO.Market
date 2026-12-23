import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_category.freezed.dart';
part 'app_category.g.dart';

/// Category metadata returned by `GET /api/v1/categories/`.
///
/// Mirrors `CategorySchema` in `server/src/schemas.py`.
@freezed
abstract class AppCategory with _$AppCategory {
  const factory({
    /// Category UUID.
    required String id,

    /// Display name shown in the storefront.
    required String name,

    /// Unique URL-safe slug passed to `GET /api/v1/apps/?category=<slug>`.
    required String slug,

    /// Number of applications currently assigned to this category.
    required int appsCount,
  }) = _AppCategory;

  factory fromJson(Map<String, Object?> json) => _$AppCategoryFromJson(json);
}
