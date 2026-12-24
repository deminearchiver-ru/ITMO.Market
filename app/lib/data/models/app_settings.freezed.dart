// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 AppThemeMode get themeMode; bool get useDynamicColor; bool get useCustomServerUrl; String? get customServerUrl; bool get isFirstRun;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.useDynamicColor, _this.useDynamicColor) || other.useDynamicColor == _this.useDynamicColor)&&(identical(other.useCustomServerUrl, _this.useCustomServerUrl) || other.useCustomServerUrl == _this.useCustomServerUrl)&&(identical(other.customServerUrl, _this.customServerUrl) || other.customServerUrl == _this.customServerUrl)&&(identical(other.isFirstRun, _this.isFirstRun) || other.isFirstRun == _this.isFirstRun));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.themeMode,_this.useDynamicColor,_this.useCustomServerUrl,_this.customServerUrl,_this.isFirstRun);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(themeMode: ${_this.themeMode}, useDynamicColor: ${_this.useDynamicColor}, useCustomServerUrl: ${_this.useCustomServerUrl}, customServerUrl: ${_this.customServerUrl}, isFirstRun: ${_this.isFirstRun})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 AppThemeMode themeMode, bool useDynamicColor, bool useCustomServerUrl, String? customServerUrl, bool isFirstRun
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? useDynamicColor = null,Object? useCustomServerUrl = null,Object? customServerUrl = freezed,Object? isFirstRun = null,}) {
  return _then(AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,useDynamicColor: null == useDynamicColor ? _self.useDynamicColor : useDynamicColor // ignore: cast_nullable_to_non_nullable
as bool,useCustomServerUrl: null == useCustomServerUrl ? _self.useCustomServerUrl : useCustomServerUrl // ignore: cast_nullable_to_non_nullable
as bool,customServerUrl: freezed == customServerUrl ? _self.customServerUrl : customServerUrl // ignore: cast_nullable_to_non_nullable
as String?,isFirstRun: null == isFirstRun ? _self.isFirstRun : isFirstRun // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _AppSettings extends AppSettings {
  const _AppSettings({this.themeMode = AppThemeMode.system, this.useDynamicColor = true, this.useCustomServerUrl = false, this.customServerUrl, this.isFirstRun = true}): super._();
  

@override@JsonKey() final  AppThemeMode themeMode;
@override@JsonKey() final  bool useDynamicColor;
@override@JsonKey() final  bool useCustomServerUrl;
@override final  String? customServerUrl;
@override@JsonKey() final  bool isFirstRun;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.useDynamicColor, useDynamicColor) || other.useDynamicColor == useDynamicColor)&&(identical(other.useCustomServerUrl, useCustomServerUrl) || other.useCustomServerUrl == useCustomServerUrl)&&(identical(other.customServerUrl, customServerUrl) || other.customServerUrl == customServerUrl)&&(identical(other.isFirstRun, isFirstRun) || other.isFirstRun == isFirstRun));
}


@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,useDynamicColor,useCustomServerUrl,customServerUrl,isFirstRun);
}

@override
String toString() {
    return 'AppSettings(themeMode: $themeMode, useDynamicColor: $useDynamicColor, useCustomServerUrl: $useCustomServerUrl, customServerUrl: $customServerUrl, isFirstRun: $isFirstRun)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 AppThemeMode themeMode, bool useDynamicColor, bool useCustomServerUrl, String? customServerUrl, bool isFirstRun
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? useDynamicColor = null,Object? useCustomServerUrl = null,Object? customServerUrl = freezed,Object? isFirstRun = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,useDynamicColor: null == useDynamicColor ? _self.useDynamicColor : useDynamicColor // ignore: cast_nullable_to_non_nullable
as bool,useCustomServerUrl: null == useCustomServerUrl ? _self.useCustomServerUrl : useCustomServerUrl // ignore: cast_nullable_to_non_nullable
as bool,customServerUrl: freezed == customServerUrl ? _self.customServerUrl : customServerUrl // ignore: cast_nullable_to_non_nullable
as String?,isFirstRun: null == isFirstRun ? _self.isFirstRun : isFirstRun // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
