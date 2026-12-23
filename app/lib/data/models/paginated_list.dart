import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_list.freezed.dart';
part 'paginated_list.g.dart';

/// Paginated response envelope shared by `AppList` and `AppBuildList` in
/// `server/src/schemas.py`.
@Freezed(genericArgumentFactories: true)
abstract class PaginatedList<T extends Object?> with _$PaginatedList<T> {
  const new _();

  const factory({
    /// Items returned in the current page slice.
    required List<T> items,

    /// Total number of matching items across all pages on the server.
    @JsonKey(name: "total") required int totalCount,

    /// Maximum page size requested (`1..100`).
    required int limit,

    /// Zero-based starting offset of this page.
    required int offset,

    /// Server-computed flag indicating whether the end of the collection has
    /// been reached (`offset + limit >= total`).
    @JsonKey(name: "end") required bool hasReachedEnd,
  }) = _PaginatedList<T>;

  factory fromJson(
    Map<String, Object?> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginatedListFromJson(json, fromJsonT);

  /// Whether more items can be requested after this page.
  ///
  /// Guards against empty pages even if [hasReachedEnd] is `false`, preventing
  /// infinite pagination loops at an unchanged [nextOffset].
  bool get hasMore => !hasReachedEnd && items.isNotEmpty;

  /// Recommended offset for fetching the next page.
  int get nextOffset => offset + items.length;

  /// Whether this page contains no items.
  bool get isEmpty => items.isEmpty;

  /// Whether this page contains at least one item.
  bool get isNotEmpty => items.isNotEmpty;
}
