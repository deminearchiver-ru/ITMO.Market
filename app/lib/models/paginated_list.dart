import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated_list.freezed.dart';
part 'paginated_list.g.dart';

/// Paginated response envelope shared by `AppList` and `AppBuildList` in
/// `server/src/schemas.py`.
@freezed
@JsonSerializable(genericArgumentFactories: true)
class const PaginatedList<T>({
  required final List<T> items,
  required final int total,
  required final int limit,
  required final int offset,
  required final bool end,
}) with _$PaginatedList<T> {
  factory fromJson(
    Map<String, Object?> json,
    T Function(Object? json) fromJsonT,
  ) => _$PaginatedListFromJson(json, fromJsonT);

  Map<String, Object?> toJson(Object? Function(T value) toJsonT) =>
      _$PaginatedListToJson(this, toJsonT);

  /// Whether more items can be requested after this page.
  bool get hasMore => !end;

  /// Recommended offset for fetching the next page.
  int get nextOffset => offset + items.length;

  /// Whether this page contains no items.
  bool get isEmpty => items.isEmpty;

  /// Whether this page contains at least one item.
  bool get isNotEmpty => items.isNotEmpty;
}
