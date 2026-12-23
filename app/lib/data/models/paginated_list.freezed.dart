// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaginatedList<T extends Object?> implements DiagnosticableTreeMixin {

/// Items returned in the current page slice.
 List<T> get items;/// Total number of matching items across all pages on the server.
@JsonKey(name: "total") int get totalCount;/// Maximum page size requested (`1..100`).
 int get limit;/// Zero-based starting offset of this page.
 int get offset;/// Server-computed flag indicating whether the end of the collection has
/// been reached (`offset + limit >= total`).
@JsonKey(name: "end") bool get hasReachedEnd;
/// Create a copy of PaginatedList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedListCopyWith<T, PaginatedList<T>> get copyWith => _$PaginatedListCopyWithImpl<T, PaginatedList<T>>(this as PaginatedList<T>, _$identity);

  /// Serializes this PaginatedList to a JSON map.
  Map<String, dynamic> toJson(Object? Function(T) toJsonT);

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as PaginatedList<T>;
  properties
    ..add(DiagnosticsProperty('type', 'PaginatedList<$T>'))
    ..add(DiagnosticsProperty('items', _this.items))..add(DiagnosticsProperty('totalCount', _this.totalCount))..add(DiagnosticsProperty('limit', _this.limit))..add(DiagnosticsProperty('offset', _this.offset))..add(DiagnosticsProperty('hasReachedEnd', _this.hasReachedEnd));
}

@override
bool operator ==(Object other) {
  final _this = this as PaginatedList<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedList<T>&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.offset, _this.offset) || other.offset == _this.offset)&&(identical(other.hasReachedEnd, _this.hasReachedEnd) || other.hasReachedEnd == _this.hasReachedEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaginatedList<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.totalCount,_this.limit,_this.offset,_this.hasReachedEnd);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as PaginatedList<T>;
  return 'PaginatedList<$T>(items: ${_this.items}, totalCount: ${_this.totalCount}, limit: ${_this.limit}, offset: ${_this.offset}, hasReachedEnd: ${_this.hasReachedEnd})';
}


}

/// @nodoc
abstract mixin class $PaginatedListCopyWith<T extends Object?,$Res>  {
  factory $PaginatedListCopyWith(PaginatedList<T> value, $Res Function(PaginatedList<T>) _then) = _$PaginatedListCopyWithImpl;
@useResult
$Res call({
 List<T> items,@JsonKey(name: "total") int totalCount, int limit, int offset,@JsonKey(name: "end") bool hasReachedEnd
});




}
/// @nodoc
class _$PaginatedListCopyWithImpl<T extends Object?,$Res>
    implements $PaginatedListCopyWith<T, $Res> {
  _$PaginatedListCopyWithImpl(this._self, this._then);

  final PaginatedList<T> _self;
  final $Res Function(PaginatedList<T>) _then;

/// Create a copy of PaginatedList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalCount = null,Object? limit = null,Object? offset = null,Object? hasReachedEnd = null,}) {
  return _then(PaginatedList(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,hasReachedEnd: null == hasReachedEnd ? _self.hasReachedEnd : hasReachedEnd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable(genericArgumentFactories: true)

class _PaginatedList<T extends Object?> extends PaginatedList<T> with DiagnosticableTreeMixin {
  const _PaginatedList({required  List<T> items, @JsonKey(name: "total") required this.totalCount, required this.limit, required this.offset, @JsonKey(name: "end") required this.hasReachedEnd}): _items = items,super._();
  factory _PaginatedList.fromJson(Map<String, dynamic> json,T Function(Object?) fromJsonT) => _$PaginatedListFromJson(json,fromJsonT);

/// Items returned in the current page slice.
 final  List<T> _items;
/// Items returned in the current page slice.
@override List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Total number of matching items across all pages on the server.
@override@JsonKey(name: "total") final  int totalCount;
/// Maximum page size requested (`1..100`).
@override final  int limit;
/// Zero-based starting offset of this page.
@override final  int offset;
/// Server-computed flag indicating whether the end of the collection has
/// been reached (`offset + limit >= total`).
@override@JsonKey(name: "end") final  bool hasReachedEnd;

/// Create a copy of PaginatedList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedListCopyWith<T, _PaginatedList<T>> get copyWith => __$PaginatedListCopyWithImpl<T, _PaginatedList<T>>(this, _$identity);

@override
Map<String, dynamic> toJson(Object? Function(T) toJsonT) {
  return _$PaginatedListToJson<T>(this, toJsonT);
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'PaginatedList<$T>'))
    ..add(DiagnosticsProperty('items', items))..add(DiagnosticsProperty('totalCount', totalCount))..add(DiagnosticsProperty('limit', limit))..add(DiagnosticsProperty('offset', offset))..add(DiagnosticsProperty('hasReachedEnd', hasReachedEnd));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedList<T>&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.offset, offset) || other.offset == offset)&&(identical(other.hasReachedEnd, hasReachedEnd) || other.hasReachedEnd == hasReachedEnd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,limit,offset,hasReachedEnd);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'PaginatedList<$T>(items: $items, totalCount: $totalCount, limit: $limit, offset: $offset, hasReachedEnd: $hasReachedEnd)';
}


}

/// @nodoc
abstract mixin class _$PaginatedListCopyWith<T extends Object?,$Res> implements $PaginatedListCopyWith<T, $Res> {
  factory _$PaginatedListCopyWith(_PaginatedList<T> value, $Res Function(_PaginatedList<T>) _then) = __$PaginatedListCopyWithImpl;
@override @useResult
$Res call({
 List<T> items,@JsonKey(name: "total") int totalCount, int limit, int offset,@JsonKey(name: "end") bool hasReachedEnd
});




}
/// @nodoc
class __$PaginatedListCopyWithImpl<T extends Object?,$Res>
    implements _$PaginatedListCopyWith<T, $Res> {
  __$PaginatedListCopyWithImpl(this._self, this._then);

  final _PaginatedList<T> _self;
  final $Res Function(_PaginatedList<T>) _then;

/// Create a copy of PaginatedList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? limit = null,Object? offset = null,Object? hasReachedEnd = null,}) {
  return _then(_PaginatedList<T>(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,offset: null == offset ? _self.offset : offset // ignore: cast_nullable_to_non_nullable
as int,hasReachedEnd: null == hasReachedEnd ? _self.hasReachedEnd : hasReachedEnd // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
