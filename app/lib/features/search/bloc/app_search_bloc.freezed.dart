// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_search_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSearchState {

 AppSearchStatus get status; String get query; String? get categorySlug; List<AppInfo> get results; List<AppCategory> get categories; int get totalCount; int get nextOffset; bool get hasMore; bool get isLoadingMore; VendingException? get error; VendingException? get paginationError; List<String> get recentQueries;
/// Create a copy of AppSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSearchStateCopyWith<AppSearchState> get copyWith => _$AppSearchStateCopyWithImpl<AppSearchState>(this as AppSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSearchState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.categorySlug, _this.categorySlug) || other.categorySlug == _this.categorySlug)&&const DeepCollectionEquality().equals(other.results, _this.results)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.nextOffset, _this.nextOffset) || other.nextOffset == _this.nextOffset)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.paginationError, _this.paginationError) || other.paginationError == _this.paginationError)&&const DeepCollectionEquality().equals(other.recentQueries, _this.recentQueries));
}


@override
int get hashCode {
  final _this = this as AppSearchState;
  return Object.hash(runtimeType,_this.status,_this.query,_this.categorySlug,const DeepCollectionEquality().hash(_this.results),const DeepCollectionEquality().hash(_this.categories),_this.totalCount,_this.nextOffset,_this.hasMore,_this.isLoadingMore,_this.error,_this.paginationError,const DeepCollectionEquality().hash(_this.recentQueries));
}

@override
String toString() {
  final _this = this as AppSearchState;
  return 'AppSearchState(status: ${_this.status}, query: ${_this.query}, categorySlug: ${_this.categorySlug}, results: ${_this.results}, categories: ${_this.categories}, totalCount: ${_this.totalCount}, nextOffset: ${_this.nextOffset}, hasMore: ${_this.hasMore}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error}, paginationError: ${_this.paginationError}, recentQueries: ${_this.recentQueries})';
}


}

/// @nodoc
abstract mixin class $AppSearchStateCopyWith<$Res>  {
  factory $AppSearchStateCopyWith(AppSearchState value, $Res Function(AppSearchState) _then) = _$AppSearchStateCopyWithImpl;
@useResult
$Res call({
 AppSearchStatus status, String query, String? categorySlug, List<AppInfo> results, List<AppCategory> categories, int totalCount, int nextOffset, bool hasMore, bool isLoadingMore, VendingException? error, VendingException? paginationError, List<String> recentQueries
});




}
/// @nodoc
class _$AppSearchStateCopyWithImpl<$Res>
    implements $AppSearchStateCopyWith<$Res> {
  _$AppSearchStateCopyWithImpl(this._self, this._then);

  final AppSearchState _self;
  final $Res Function(AppSearchState) _then;

/// Create a copy of AppSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? query = null,Object? categorySlug = freezed,Object? results = null,Object? categories = null,Object? totalCount = null,Object? nextOffset = null,Object? hasMore = null,Object? isLoadingMore = null,Object? error = freezed,Object? paginationError = freezed,Object? recentQueries = null,}) {
  return _then(AppSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppSearchStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<AppCategory>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextOffset: null == nextOffset ? _self.nextOffset : nextOffset // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,paginationError: freezed == paginationError ? _self.paginationError : paginationError // ignore: cast_nullable_to_non_nullable
as VendingException?,recentQueries: null == recentQueries ? _self.recentQueries : recentQueries // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}



/// @nodoc


class _AppSearchState extends AppSearchState {
  const _AppSearchState({this.status = AppSearchStatus.initial, this.query = "", this.categorySlug,  List<AppInfo> results = const <AppInfo>[],  List<AppCategory> categories = const <AppCategory>[], this.totalCount = 0, this.nextOffset = 0, this.hasMore = false, this.isLoadingMore = false, this.error, this.paginationError,  List<String> recentQueries = const <String>[]}): _results = results,_categories = categories,_recentQueries = recentQueries,super._();
  

@override@JsonKey() final  AppSearchStatus status;
@override@JsonKey() final  String query;
@override final  String? categorySlug;
 final  List<AppInfo> _results;
@override@JsonKey() List<AppInfo> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}

 final  List<AppCategory> _categories;
@override@JsonKey() List<AppCategory> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

@override@JsonKey() final  int totalCount;
@override@JsonKey() final  int nextOffset;
@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool isLoadingMore;
@override final  VendingException? error;
@override final  VendingException? paginationError;
 final  List<String> _recentQueries;
@override@JsonKey() List<String> get recentQueries {
  if (_recentQueries is EqualUnmodifiableListView) return _recentQueries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentQueries);
}


/// Create a copy of AppSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSearchStateCopyWith<_AppSearchState> get copyWith => __$AppSearchStateCopyWithImpl<_AppSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSearchState&&(identical(other.status, status) || other.status == status)&&(identical(other.query, query) || other.query == query)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug)&&const DeepCollectionEquality().equals(other.results, _results)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextOffset, nextOffset) || other.nextOffset == nextOffset)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error)&&(identical(other.paginationError, paginationError) || other.paginationError == paginationError)&&const DeepCollectionEquality().equals(other.recentQueries, _recentQueries));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,query,categorySlug,const DeepCollectionEquality().hash(_results),const DeepCollectionEquality().hash(_categories),totalCount,nextOffset,hasMore,isLoadingMore,error,paginationError,const DeepCollectionEquality().hash(_recentQueries));
}

@override
String toString() {
    return 'AppSearchState(status: $status, query: $query, categorySlug: $categorySlug, results: $results, categories: $categories, totalCount: $totalCount, nextOffset: $nextOffset, hasMore: $hasMore, isLoadingMore: $isLoadingMore, error: $error, paginationError: $paginationError, recentQueries: $recentQueries)';
}


}

/// @nodoc
abstract mixin class _$AppSearchStateCopyWith<$Res> implements $AppSearchStateCopyWith<$Res> {
  factory _$AppSearchStateCopyWith(_AppSearchState value, $Res Function(_AppSearchState) _then) = __$AppSearchStateCopyWithImpl;
@override @useResult
$Res call({
 AppSearchStatus status, String query, String? categorySlug, List<AppInfo> results, List<AppCategory> categories, int totalCount, int nextOffset, bool hasMore, bool isLoadingMore, VendingException? error, VendingException? paginationError, List<String> recentQueries
});




}
/// @nodoc
class __$AppSearchStateCopyWithImpl<$Res>
    implements _$AppSearchStateCopyWith<$Res> {
  __$AppSearchStateCopyWithImpl(this._self, this._then);

  final _AppSearchState _self;
  final $Res Function(_AppSearchState) _then;

/// Create a copy of AppSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? query = null,Object? categorySlug = freezed,Object? results = null,Object? categories = null,Object? totalCount = null,Object? nextOffset = null,Object? hasMore = null,Object? isLoadingMore = null,Object? error = freezed,Object? paginationError = freezed,Object? recentQueries = null,}) {
  return _then(_AppSearchState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppSearchStatus,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<AppCategory>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextOffset: null == nextOffset ? _self.nextOffset : nextOffset // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,paginationError: freezed == paginationError ? _self.paginationError : paginationError // ignore: cast_nullable_to_non_nullable
as VendingException?,recentQueries: null == recentQueries ? _self._recentQueries : recentQueries // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
