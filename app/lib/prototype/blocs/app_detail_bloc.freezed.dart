// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppDetailState {

 AppDetailStatus get status; String? get appId; AppInfo? get app; AppCategory? get category; Uri? get iconUri; bool get hasIcon; List<Uri> get screenshotUris; List<AppBuild> get latestBuilds; AppBuild? get recommendedBuild; List<AppInfo> get similarApps; VendingException? get error;
/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppDetailStateCopyWith<AppDetailState> get copyWith => _$AppDetailStateCopyWithImpl<AppDetailState>(this as AppDetailState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppDetailState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppDetailState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.appId, _this.appId) || other.appId == _this.appId)&&(identical(other.app, _this.app) || other.app == _this.app)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.iconUri, _this.iconUri) || other.iconUri == _this.iconUri)&&(identical(other.hasIcon, _this.hasIcon) || other.hasIcon == _this.hasIcon)&&const DeepCollectionEquality().equals(other.screenshotUris, _this.screenshotUris)&&const DeepCollectionEquality().equals(other.latestBuilds, _this.latestBuilds)&&(identical(other.recommendedBuild, _this.recommendedBuild) || other.recommendedBuild == _this.recommendedBuild)&&const DeepCollectionEquality().equals(other.similarApps, _this.similarApps)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as AppDetailState;
  return Object.hash(runtimeType,_this.status,_this.appId,_this.app,_this.category,_this.iconUri,_this.hasIcon,const DeepCollectionEquality().hash(_this.screenshotUris),const DeepCollectionEquality().hash(_this.latestBuilds),_this.recommendedBuild,const DeepCollectionEquality().hash(_this.similarApps),_this.error);
}

@override
String toString() {
  final _this = this as AppDetailState;
  return 'AppDetailState(status: ${_this.status}, appId: ${_this.appId}, app: ${_this.app}, category: ${_this.category}, iconUri: ${_this.iconUri}, hasIcon: ${_this.hasIcon}, screenshotUris: ${_this.screenshotUris}, latestBuilds: ${_this.latestBuilds}, recommendedBuild: ${_this.recommendedBuild}, similarApps: ${_this.similarApps}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $AppDetailStateCopyWith<$Res>  {
  factory $AppDetailStateCopyWith(AppDetailState value, $Res Function(AppDetailState) _then) = _$AppDetailStateCopyWithImpl;
@useResult
$Res call({
 AppDetailStatus status, String? appId, AppInfo? app, AppCategory? category, Uri? iconUri, bool hasIcon, List<Uri> screenshotUris, List<AppBuild> latestBuilds, AppBuild? recommendedBuild, List<AppInfo> similarApps, VendingException? error
});


$AppInfoCopyWith<$Res>? get app;$AppCategoryCopyWith<$Res>? get category;$AppBuildCopyWith<$Res>? get recommendedBuild;

}
/// @nodoc
class _$AppDetailStateCopyWithImpl<$Res>
    implements $AppDetailStateCopyWith<$Res> {
  _$AppDetailStateCopyWithImpl(this._self, this._then);

  final AppDetailState _self;
  final $Res Function(AppDetailState) _then;

/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? appId = freezed,Object? app = freezed,Object? category = freezed,Object? iconUri = freezed,Object? hasIcon = null,Object? screenshotUris = null,Object? latestBuilds = null,Object? recommendedBuild = freezed,Object? similarApps = null,Object? error = freezed,}) {
  return _then(AppDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppDetailStatus,appId: freezed == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String?,app: freezed == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as AppInfo?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory?,iconUri: freezed == iconUri ? _self.iconUri : iconUri // ignore: cast_nullable_to_non_nullable
as Uri?,hasIcon: null == hasIcon ? _self.hasIcon : hasIcon // ignore: cast_nullable_to_non_nullable
as bool,screenshotUris: null == screenshotUris ? _self.screenshotUris : screenshotUris // ignore: cast_nullable_to_non_nullable
as List<Uri>,latestBuilds: null == latestBuilds ? _self.latestBuilds : latestBuilds // ignore: cast_nullable_to_non_nullable
as List<AppBuild>,recommendedBuild: freezed == recommendedBuild ? _self.recommendedBuild : recommendedBuild // ignore: cast_nullable_to_non_nullable
as AppBuild?,similarApps: null == similarApps ? _self.similarApps : similarApps // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,
  ));
}
/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInfoCopyWith<$Res>? get app {
    if (_self.app == null) {
    return null;
  }

  return $AppInfoCopyWith<$Res>(_self.app!, (value) {
    return _then(_self.copyWith(app: value));
  });
}/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppCategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $AppCategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppBuildCopyWith<$Res>? get recommendedBuild {
    if (_self.recommendedBuild == null) {
    return null;
  }

  return $AppBuildCopyWith<$Res>(_self.recommendedBuild!, (value) {
    return _then(_self.copyWith(recommendedBuild: value));
  });
}
}



/// @nodoc


class _AppDetailState extends AppDetailState {
  const _AppDetailState({this.status = AppDetailStatus.initial, this.appId, this.app, this.category, this.iconUri, this.hasIcon = false,  List<Uri> screenshotUris = const <Uri>[],  List<AppBuild> latestBuilds = const <AppBuild>[], this.recommendedBuild,  List<AppInfo> similarApps = const <AppInfo>[], this.error}): _screenshotUris = screenshotUris,_latestBuilds = latestBuilds,_similarApps = similarApps,super._();
  

@override@JsonKey() final  AppDetailStatus status;
@override final  String? appId;
@override final  AppInfo? app;
@override final  AppCategory? category;
@override final  Uri? iconUri;
@override@JsonKey() final  bool hasIcon;
 final  List<Uri> _screenshotUris;
@override@JsonKey() List<Uri> get screenshotUris {
  if (_screenshotUris is EqualUnmodifiableListView) return _screenshotUris;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_screenshotUris);
}

 final  List<AppBuild> _latestBuilds;
@override@JsonKey() List<AppBuild> get latestBuilds {
  if (_latestBuilds is EqualUnmodifiableListView) return _latestBuilds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_latestBuilds);
}

@override final  AppBuild? recommendedBuild;
 final  List<AppInfo> _similarApps;
@override@JsonKey() List<AppInfo> get similarApps {
  if (_similarApps is EqualUnmodifiableListView) return _similarApps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_similarApps);
}

@override final  VendingException? error;

/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppDetailStateCopyWith<_AppDetailState> get copyWith => __$AppDetailStateCopyWithImpl<_AppDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppDetailState&&(identical(other.status, status) || other.status == status)&&(identical(other.appId, appId) || other.appId == appId)&&(identical(other.app, app) || other.app == app)&&(identical(other.category, category) || other.category == category)&&(identical(other.iconUri, iconUri) || other.iconUri == iconUri)&&(identical(other.hasIcon, hasIcon) || other.hasIcon == hasIcon)&&const DeepCollectionEquality().equals(other.screenshotUris, _screenshotUris)&&const DeepCollectionEquality().equals(other.latestBuilds, _latestBuilds)&&(identical(other.recommendedBuild, recommendedBuild) || other.recommendedBuild == recommendedBuild)&&const DeepCollectionEquality().equals(other.similarApps, _similarApps)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,appId,app,category,iconUri,hasIcon,const DeepCollectionEquality().hash(_screenshotUris),const DeepCollectionEquality().hash(_latestBuilds),recommendedBuild,const DeepCollectionEquality().hash(_similarApps),error);
}

@override
String toString() {
    return 'AppDetailState(status: $status, appId: $appId, app: $app, category: $category, iconUri: $iconUri, hasIcon: $hasIcon, screenshotUris: $screenshotUris, latestBuilds: $latestBuilds, recommendedBuild: $recommendedBuild, similarApps: $similarApps, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AppDetailStateCopyWith<$Res> implements $AppDetailStateCopyWith<$Res> {
  factory _$AppDetailStateCopyWith(_AppDetailState value, $Res Function(_AppDetailState) _then) = __$AppDetailStateCopyWithImpl;
@override @useResult
$Res call({
 AppDetailStatus status, String? appId, AppInfo? app, AppCategory? category, Uri? iconUri, bool hasIcon, List<Uri> screenshotUris, List<AppBuild> latestBuilds, AppBuild? recommendedBuild, List<AppInfo> similarApps, VendingException? error
});


@override $AppInfoCopyWith<$Res>? get app;@override $AppCategoryCopyWith<$Res>? get category;@override $AppBuildCopyWith<$Res>? get recommendedBuild;

}
/// @nodoc
class __$AppDetailStateCopyWithImpl<$Res>
    implements _$AppDetailStateCopyWith<$Res> {
  __$AppDetailStateCopyWithImpl(this._self, this._then);

  final _AppDetailState _self;
  final $Res Function(_AppDetailState) _then;

/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? appId = freezed,Object? app = freezed,Object? category = freezed,Object? iconUri = freezed,Object? hasIcon = null,Object? screenshotUris = null,Object? latestBuilds = null,Object? recommendedBuild = freezed,Object? similarApps = null,Object? error = freezed,}) {
  return _then(_AppDetailState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppDetailStatus,appId: freezed == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String?,app: freezed == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as AppInfo?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory?,iconUri: freezed == iconUri ? _self.iconUri : iconUri // ignore: cast_nullable_to_non_nullable
as Uri?,hasIcon: null == hasIcon ? _self.hasIcon : hasIcon // ignore: cast_nullable_to_non_nullable
as bool,screenshotUris: null == screenshotUris ? _self._screenshotUris : screenshotUris // ignore: cast_nullable_to_non_nullable
as List<Uri>,latestBuilds: null == latestBuilds ? _self._latestBuilds : latestBuilds // ignore: cast_nullable_to_non_nullable
as List<AppBuild>,recommendedBuild: freezed == recommendedBuild ? _self.recommendedBuild : recommendedBuild // ignore: cast_nullable_to_non_nullable
as AppBuild?,similarApps: null == similarApps ? _self._similarApps : similarApps // ignore: cast_nullable_to_non_nullable
as List<AppInfo>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,
  ));
}

/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInfoCopyWith<$Res>? get app {
    if (_self.app == null) {
    return null;
  }

  return $AppInfoCopyWith<$Res>(_self.app!, (value) {
    return _then(_self.copyWith(app: value));
  });
}/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppCategoryCopyWith<$Res>? get category {
    if (_self.category == null) {
    return null;
  }

  return $AppCategoryCopyWith<$Res>(_self.category!, (value) {
    return _then(_self.copyWith(category: value));
  });
}/// Create a copy of AppDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppBuildCopyWith<$Res>? get recommendedBuild {
    if (_self.recommendedBuild == null) {
    return null;
  }

  return $AppBuildCopyWith<$Res>(_self.recommendedBuild!, (value) {
    return _then(_self.copyWith(recommendedBuild: value));
  });
}
}

// dart format on
