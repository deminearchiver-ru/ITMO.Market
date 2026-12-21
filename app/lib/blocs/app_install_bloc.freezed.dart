// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_install_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppInstallNotice {

 String get packageName;
/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallNoticeCopyWith<AppInstallNotice> get copyWith => _$AppInstallNoticeCopyWithImpl<AppInstallNotice>(this as AppInstallNotice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppInstallNotice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallNotice&&(identical(other.packageName, _this.packageName) || other.packageName == _this.packageName));
}


@override
int get hashCode {
  final _this = this as AppInstallNotice;
  return Object.hash(runtimeType,_this.packageName);
}

@override
String toString() {
  final _this = this as AppInstallNotice;
  return 'AppInstallNotice(packageName: ${_this.packageName})';
}


}

/// @nodoc
abstract mixin class $AppInstallNoticeCopyWith<$Res>  {
  factory $AppInstallNoticeCopyWith(AppInstallNotice value, $Res Function(AppInstallNotice) _then) = _$AppInstallNoticeCopyWithImpl;
@useResult
$Res call({
 String packageName
});




}
/// @nodoc
class _$AppInstallNoticeCopyWithImpl<$Res>
    implements $AppInstallNoticeCopyWith<$Res> {
  _$AppInstallNoticeCopyWithImpl(this._self, this._then);

  final AppInstallNotice _self;
  final $Res Function(AppInstallNotice) _then;

/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? packageName = null,}) {
  return _then(_self.copyWith(
packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc


class AppInstallOpened implements AppInstallNotice {
  const AppInstallOpened({required this.packageName});
  

@override final  String packageName;

/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallOpenedCopyWith<AppInstallOpened> get copyWith => _$AppInstallOpenedCopyWithImpl<AppInstallOpened>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallOpened&&(identical(other.packageName, packageName) || other.packageName == packageName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,packageName);
}

@override
String toString() {
    return 'AppInstallNotice.appOpened(packageName: $packageName)';
}


}

/// @nodoc
abstract mixin class $AppInstallOpenedCopyWith<$Res> implements $AppInstallNoticeCopyWith<$Res> {
  factory $AppInstallOpenedCopyWith(AppInstallOpened value, $Res Function(AppInstallOpened) _then) = _$AppInstallOpenedCopyWithImpl;
@override @useResult
$Res call({
 String packageName
});




}
/// @nodoc
class _$AppInstallOpenedCopyWithImpl<$Res>
    implements $AppInstallOpenedCopyWith<$Res> {
  _$AppInstallOpenedCopyWithImpl(this._self, this._then);

  final AppInstallOpened _self;
  final $Res Function(AppInstallOpened) _then;

/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packageName = null,}) {
  return _then(AppInstallOpened(
packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AppInstallOpenFailed implements AppInstallNotice {
  const AppInstallOpenFailed({required this.packageName});
  

@override final  String packageName;

/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallOpenFailedCopyWith<AppInstallOpenFailed> get copyWith => _$AppInstallOpenFailedCopyWithImpl<AppInstallOpenFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallOpenFailed&&(identical(other.packageName, packageName) || other.packageName == packageName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,packageName);
}

@override
String toString() {
    return 'AppInstallNotice.appOpenFailed(packageName: $packageName)';
}


}

/// @nodoc
abstract mixin class $AppInstallOpenFailedCopyWith<$Res> implements $AppInstallNoticeCopyWith<$Res> {
  factory $AppInstallOpenFailedCopyWith(AppInstallOpenFailed value, $Res Function(AppInstallOpenFailed) _then) = _$AppInstallOpenFailedCopyWithImpl;
@override @useResult
$Res call({
 String packageName
});




}
/// @nodoc
class _$AppInstallOpenFailedCopyWithImpl<$Res>
    implements $AppInstallOpenFailedCopyWith<$Res> {
  _$AppInstallOpenFailedCopyWithImpl(this._self, this._then);

  final AppInstallOpenFailed _self;
  final $Res Function(AppInstallOpenFailed) _then;

/// Create a copy of AppInstallNotice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? packageName = null,}) {
  return _then(AppInstallOpenFailed(
packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AppInstallState {

 Map<String, AppInstallStatus> get statuses; AppInstallNotice? get notice;
/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallStateCopyWith<AppInstallState> get copyWith => _$AppInstallStateCopyWithImpl<AppInstallState>(this as AppInstallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppInstallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallState&&const DeepCollectionEquality().equals(other.statuses, _this.statuses)&&(identical(other.notice, _this.notice) || other.notice == _this.notice));
}


@override
int get hashCode {
  final _this = this as AppInstallState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.statuses),_this.notice);
}

@override
String toString() {
  final _this = this as AppInstallState;
  return 'AppInstallState(statuses: ${_this.statuses}, notice: ${_this.notice})';
}


}

/// @nodoc
abstract mixin class $AppInstallStateCopyWith<$Res>  {
  factory $AppInstallStateCopyWith(AppInstallState value, $Res Function(AppInstallState) _then) = _$AppInstallStateCopyWithImpl;
@useResult
$Res call({
 Map<String, AppInstallStatus> statuses, AppInstallNotice? notice
});


$AppInstallNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class _$AppInstallStateCopyWithImpl<$Res>
    implements $AppInstallStateCopyWith<$Res> {
  _$AppInstallStateCopyWithImpl(this._self, this._then);

  final AppInstallState _self;
  final $Res Function(AppInstallState) _then;

/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? statuses = null,Object? notice = freezed,}) {
  return _then(AppInstallState(
statuses: null == statuses ? _self.statuses : statuses // ignore: cast_nullable_to_non_nullable
as Map<String, AppInstallStatus>,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as AppInstallNotice?,
  ));
}
/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInstallNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $AppInstallNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}



/// @nodoc


class _AppInstallState extends AppInstallState {
  const _AppInstallState({ Map<String, AppInstallStatus> statuses = const <String, AppInstallStatus>{}, this.notice}): _statuses = statuses,super._();
  

 final  Map<String, AppInstallStatus> _statuses;
@override@JsonKey() Map<String, AppInstallStatus> get statuses {
  if (_statuses is EqualUnmodifiableMapView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_statuses);
}

@override final  AppInstallNotice? notice;

/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppInstallStateCopyWith<_AppInstallState> get copyWith => __$AppInstallStateCopyWithImpl<_AppInstallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppInstallState&&const DeepCollectionEquality().equals(other.statuses, _statuses)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_statuses),notice);
}

@override
String toString() {
    return 'AppInstallState(statuses: $statuses, notice: $notice)';
}


}

/// @nodoc
abstract mixin class _$AppInstallStateCopyWith<$Res> implements $AppInstallStateCopyWith<$Res> {
  factory _$AppInstallStateCopyWith(_AppInstallState value, $Res Function(_AppInstallState) _then) = __$AppInstallStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, AppInstallStatus> statuses, AppInstallNotice? notice
});


@override $AppInstallNoticeCopyWith<$Res>? get notice;

}
/// @nodoc
class __$AppInstallStateCopyWithImpl<$Res>
    implements _$AppInstallStateCopyWith<$Res> {
  __$AppInstallStateCopyWithImpl(this._self, this._then);

  final _AppInstallState _self;
  final $Res Function(_AppInstallState) _then;

/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? statuses = null,Object? notice = freezed,}) {
  return _then(_AppInstallState(
statuses: null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as Map<String, AppInstallStatus>,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as AppInstallNotice?,
  ));
}

/// Create a copy of AppInstallState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInstallNoticeCopyWith<$Res>? get notice {
    if (_self.notice == null) {
    return null;
  }

  return $AppInstallNoticeCopyWith<$Res>(_self.notice!, (value) {
    return _then(_self.copyWith(notice: value));
  });
}
}

// dart format on
