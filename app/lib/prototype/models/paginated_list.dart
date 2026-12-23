import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_list.freezed.dart';
part 'paginated_list.g.dart';

/// Paginated response envelope shared by `AppList` and `AppBuildList` in
/// `server/src/schemas.py`.
@Freezed(genericArgumentFactories: true)
abstract class PaginatedList<T extends Object?> with _$PaginatedList<T> {
  const new _();

  const factory({
    required List<T> items,
    @JsonKey(name: "total") required int totalCount,
    required int limit,
    required int offset,
    @JsonKey(name: "end") required bool hasReachedEnd,
  }) = _PaginatedList<T>;

  factory fromJson(
    Map<String, Object?> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginatedListFromJson(json, fromJsonT);

  /// Whether more items can be requested after this page.
  bool get hasMore => !hasReachedEnd;

  /// Recommended offset for fetching the next page.
  int get nextOffset => offset + items.length;

  /// Whether this page contains no items.
  bool get isEmpty => items.isEmpty;

  /// Whether this page contains at least one item.
  bool get isNotEmpty => items.isNotEmpty;
}
