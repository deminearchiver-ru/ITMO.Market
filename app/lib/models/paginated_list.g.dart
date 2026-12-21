// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaginatedList<T> _$PaginatedListFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => $checkedCreate('_PaginatedList', json, ($checkedConvert) {
  final val = _PaginatedList<T>(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>).map(fromJsonT).toList(),
    ),
    total: $checkedConvert('total', (v) => (v as num).toInt()),
    limit: $checkedConvert('limit', (v) => (v as num).toInt()),
    offset: $checkedConvert('offset', (v) => (v as num).toInt()),
    end: $checkedConvert('end', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$PaginatedListToJson<T>(
  _PaginatedList<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'items': instance.items.map(toJsonT).toList(),
  'total': instance.total,
  'limit': instance.limit,
  'offset': instance.offset,
  'end': instance.end,
};
