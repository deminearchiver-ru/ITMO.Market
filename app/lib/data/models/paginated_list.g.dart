// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaginatedList<T> _$PaginatedListFromJson<T extends Object?>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('_PaginatedList', json, ($checkedConvert) {
  final val = _PaginatedList<T>(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>).map(fromJsonT).toList(),
    ),
    totalCount: $checkedConvert('total', (v) => (v as num).toInt()),
    limit: $checkedConvert('limit', (v) => (v as num).toInt()),
    offset: $checkedConvert('offset', (v) => (v as num).toInt()),
    hasReachedEnd: $checkedConvert('end', (v) => v as bool),
  );
  return val;
}, fieldKeyMap: const {'totalCount': 'total', 'hasReachedEnd': 'end'});

Map<String, dynamic> _$PaginatedListToJson<T extends Object?>(
  _PaginatedList<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'items': instance.items.map(toJsonT).toList(),
  'total': instance.totalCount,
  'limit': instance.limit,
  'offset': instance.offset,
  'end': instance.hasReachedEnd,
};
