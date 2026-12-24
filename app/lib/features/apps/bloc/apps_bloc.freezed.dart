// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'apps_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppsState {

 AppsStatus get status; String? get categorySlug; List<AppInfo> get apps; List<AppCategory> get categories; int get totalCount; int get nextOffset; bool get hasMore; bool get isLoadingMore; VendingException? get error; VendingException? get paginationError; Map<String, List<Uri>> get screenshotsByAppId; Set<String> get loadingScreenshotAppIds;
/// Create a copy of AppsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppsStateCopyWith<AppsState> get copyWith => _$AppsStateCopyWithImpl<AppsState>(this as AppsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.categorySlug, _this.categorySlug) || other.categorySlug == _this.categorySlug)&&const DeepCollectionEquality().equals(other.apps, _this.apps)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.nextOffset, _this.nextOffset) || other.nextOffset == _this.nextOffset)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.isLoadingMore, _this.isLoadingMore) || other.isLoadingMore == _this.isLoadingMore)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.paginationError, _this.paginationError) || other.paginationError == _this.paginationError)&&const DeepCollectionEquality().equals(other.screenshotsByAppId, _this.screenshotsByAppId)&&const DeepCollectionEquality().equals(other.loadingScreenshotAppIds, _this.loadingScreenshotAppIds));
}


@override
int get hashCode {
  final _this = this as AppsState;
  return Object.hash(runtimeType,_this.status,_this.categorySlug,const DeepCollectionEquality().hash(_this.apps),const DeepCollectionEquality().hash(_this.categories),_this.totalCount,_this.nextOffset,_this.hasMore,_this.isLoadingMore,_this.error,_this.paginationError,const DeepCollectionEquality().hash(_this.screenshotsByAppId),const DeepCollectionEquality().hash(_this.loadingScreenshotAppIds));
}

@override
String toString() {
  final _this = this as AppsState;
  return 'AppsState(status: ${_this.status}, categorySlug: ${_this.categorySlug}, apps: ${_this.apps}, categories: ${_this.categories}, totalCount: ${_this.totalCount}, nextOffset: ${_this.nextOffset}, hasMore: ${_this.hasMore}, isLoadingMore: ${_this.isLoadingMore}, error: ${_this.error}, paginationError: ${_this.paginationError}, screenshotsByAppId: ${_this.screenshotsByAppId}, loadingScreenshotAppIds: ${_this.loadingScreenshotAppIds})';
}


}

/// @nodoc
abstract mixin class $AppsStateCopyWith<$Res>  {
  factory $AppsStateCopyWith(AppsState value, $Res Function(AppsState) _then) = _$AppsStateCopyWithImpl;
@useResult
$Res call({
 AppsStatus status, String? categorySlug, List<AppInfo> apps, List<AppCategory> categories, int totalCount, int nextOffset, bool hasMore, bool isLoadingMore, VendingException? error, VendingException? paginationError, Map<String, List<Uri>> screenshotsByAppId, Set<String> loadingScreenshotAppIds
});




}
/// @nodoc
class _$AppsStateCopyWithImpl<$Res>
    implements $AppsStateCopyWith<$Res> {
  _$AppsStateCopyWithImpl(this._self, this._then);

  final AppsState _self;
  final $Res Function(AppsState) _then;

/// Create a copy of AppsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? categorySlug = freezed,Object? apps = null,Object? categories = null,Object? totalCount = null,Object? nextOffset = null,Object? hasMore = null,Object? isLoadingMore = null,Object? error = freezed,Object? paginationError = freezed,Object? screenshotsByAppId = null,Object? loadingScreenshotAppIds = null,}) {
  return _then(AppsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppsStatus,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<AppCategory>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextOffset: null == nextOffset ? _self.nextOffset : nextOffset // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,paginationError: freezed == paginationError ? _self.paginationError : paginationError // ignore: cast_nullable_to_non_nullable
as VendingException?,screenshotsByAppId: null == screenshotsByAppId ? _self.screenshotsByAppId : screenshotsByAppId // ignore: cast_nullable_to_non_nullable
as Map<String, List<Uri>>,loadingScreenshotAppIds: null == loadingScreenshotAppIds ? _self.loadingScreenshotAppIds : loadingScreenshotAppIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}



/// @nodoc


class _AppsState extends AppsState {
  const _AppsState({this.status = AppsStatus.initial, this.categorySlug,  List<AppInfo> apps = const <AppInfo>[],  List<AppCategory> categories = const <AppCategory>[], this.totalCount = 0, this.nextOffset = 0, this.hasMore = true, this.isLoadingMore = false, this.error, this.paginationError,  Map<String, List<Uri>> screenshotsByAppId = const <String, List<Uri>>{},  Set<String> loadingScreenshotAppIds = const <String>{}}): _apps = apps,_categories = categories,_screenshotsByAppId = screenshotsByAppId,_loadingScreenshotAppIds = loadingScreenshotAppIds,super._();
  

@override@JsonKey() final  AppsStatus status;
@override final  String? categorySlug;
 final  List<AppInfo> _apps;
@override@JsonKey() List<AppInfo> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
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
 final  Map<String, List<Uri>> _screenshotsByAppId;
@override@JsonKey() Map<String, List<Uri>> get screenshotsByAppId {
  if (_screenshotsByAppId is EqualUnmodifiableMapView) return _screenshotsByAppId;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_screenshotsByAppId);
}

 final  Set<String> _loadingScreenshotAppIds;
@override@JsonKey() Set<String> get loadingScreenshotAppIds {
  if (_loadingScreenshotAppIds is EqualUnmodifiableSetView) return _loadingScreenshotAppIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_loadingScreenshotAppIds);
}


/// Create a copy of AppsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppsStateCopyWith<_AppsState> get copyWith => __$AppsStateCopyWithImpl<_AppsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppsState&&(identical(other.status, status) || other.status == status)&&(identical(other.categorySlug, categorySlug) || other.categorySlug == categorySlug)&&const DeepCollectionEquality().equals(other.apps, _apps)&&const DeepCollectionEquality().equals(other.categories, _categories)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextOffset, nextOffset) || other.nextOffset == nextOffset)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.error, error) || other.error == error)&&(identical(other.paginationError, paginationError) || other.paginationError == paginationError)&&const DeepCollectionEquality().equals(other.screenshotsByAppId, _screenshotsByAppId)&&const DeepCollectionEquality().equals(other.loadingScreenshotAppIds, _loadingScreenshotAppIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,categorySlug,const DeepCollectionEquality().hash(_apps),const DeepCollectionEquality().hash(_categories),totalCount,nextOffset,hasMore,isLoadingMore,error,paginationError,const DeepCollectionEquality().hash(_screenshotsByAppId),const DeepCollectionEquality().hash(_loadingScreenshotAppIds));
}

@override
String toString() {
    return 'AppsState(status: $status, categorySlug: $categorySlug, apps: $apps, categories: $categories, totalCount: $totalCount, nextOffset: $nextOffset, hasMore: $hasMore, isLoadingMore: $isLoadingMore, error: $error, paginationError: $paginationError, screenshotsByAppId: $screenshotsByAppId, loadingScreenshotAppIds: $loadingScreenshotAppIds)';
}


}

/// @nodoc
abstract mixin class _$AppsStateCopyWith<$Res> implements $AppsStateCopyWith<$Res> {
  factory _$AppsStateCopyWith(_AppsState value, $Res Function(_AppsState) _then) = __$AppsStateCopyWithImpl;
@override @useResult
$Res call({
 AppsStatus status, String? categorySlug, List<AppInfo> apps, List<AppCategory> categories, int totalCount, int nextOffset, bool hasMore, bool isLoadingMore, VendingException? error, VendingException? paginationError, Map<String, List<Uri>> screenshotsByAppId, Set<String> loadingScreenshotAppIds
});




}
/// @nodoc
class __$AppsStateCopyWithImpl<$Res>
    implements _$AppsStateCopyWith<$Res> {
  __$AppsStateCopyWithImpl(this._self, this._then);

  final _AppsState _self;
  final $Res Function(_AppsState) _then;

/// Create a copy of AppsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? categorySlug = freezed,Object? apps = null,Object? categories = null,Object? totalCount = null,Object? nextOffset = null,Object? hasMore = null,Object? isLoadingMore = null,Object? error = freezed,Object? paginationError = freezed,Object? screenshotsByAppId = null,Object? loadingScreenshotAppIds = null,}) {
  return _then(_AppsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppsStatus,categorySlug: freezed == categorySlug ? _self.categorySlug : categorySlug // ignore: cast_nullable_to_non_nullable
as String?,apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<AppCategory>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextOffset: null == nextOffset ? _self.nextOffset : nextOffset // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,paginationError: freezed == paginationError ? _self.paginationError : paginationError // ignore: cast_nullable_to_non_nullable
as VendingException?,screenshotsByAppId: null == screenshotsByAppId ? _self._screenshotsByAppId : screenshotsByAppId // ignore: cast_nullable_to_non_nullable
as Map<String, List<Uri>>,loadingScreenshotAppIds: null == loadingScreenshotAppIds ? _self._loadingScreenshotAppIds : loadingScreenshotAppIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
