// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingState {

 List<Uri> get iconUris; bool get iconsLoaded; bool get isAndroidPermissionsSupported; bool get canRequestPackageInstalls; bool get canPostNotifications;
/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingStateCopyWith<OnboardingState> get copyWith => _$OnboardingStateCopyWithImpl<OnboardingState>(this as OnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingState&&const DeepCollectionEquality().equals(other.iconUris, _this.iconUris)&&(identical(other.iconsLoaded, _this.iconsLoaded) || other.iconsLoaded == _this.iconsLoaded)&&(identical(other.isAndroidPermissionsSupported, _this.isAndroidPermissionsSupported) || other.isAndroidPermissionsSupported == _this.isAndroidPermissionsSupported)&&(identical(other.canRequestPackageInstalls, _this.canRequestPackageInstalls) || other.canRequestPackageInstalls == _this.canRequestPackageInstalls)&&(identical(other.canPostNotifications, _this.canPostNotifications) || other.canPostNotifications == _this.canPostNotifications));
}


@override
int get hashCode {
  final _this = this as OnboardingState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.iconUris),_this.iconsLoaded,_this.isAndroidPermissionsSupported,_this.canRequestPackageInstalls,_this.canPostNotifications);
}

@override
String toString() {
  final _this = this as OnboardingState;
  return 'OnboardingState(iconUris: ${_this.iconUris}, iconsLoaded: ${_this.iconsLoaded}, isAndroidPermissionsSupported: ${_this.isAndroidPermissionsSupported}, canRequestPackageInstalls: ${_this.canRequestPackageInstalls}, canPostNotifications: ${_this.canPostNotifications})';
}


}

/// @nodoc
abstract mixin class $OnboardingStateCopyWith<$Res>  {
  factory $OnboardingStateCopyWith(OnboardingState value, $Res Function(OnboardingState) _then) = _$OnboardingStateCopyWithImpl;
@useResult
$Res call({
 List<Uri> iconUris, bool iconsLoaded, bool isAndroidPermissionsSupported, bool canRequestPackageInstalls, bool canPostNotifications
});




}
/// @nodoc
class _$OnboardingStateCopyWithImpl<$Res>
    implements $OnboardingStateCopyWith<$Res> {
  _$OnboardingStateCopyWithImpl(this._self, this._then);

  final OnboardingState _self;
  final $Res Function(OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? iconUris = null,Object? iconsLoaded = null,Object? isAndroidPermissionsSupported = null,Object? canRequestPackageInstalls = null,Object? canPostNotifications = null,}) {
  return _then(OnboardingState(
iconUris: null == iconUris ? _self.iconUris : iconUris // ignore: cast_nullable_to_non_nullable
as List<Uri>,iconsLoaded: null == iconsLoaded ? _self.iconsLoaded : iconsLoaded // ignore: cast_nullable_to_non_nullable
as bool,isAndroidPermissionsSupported: null == isAndroidPermissionsSupported ? _self.isAndroidPermissionsSupported : isAndroidPermissionsSupported // ignore: cast_nullable_to_non_nullable
as bool,canRequestPackageInstalls: null == canRequestPackageInstalls ? _self.canRequestPackageInstalls : canRequestPackageInstalls // ignore: cast_nullable_to_non_nullable
as bool,canPostNotifications: null == canPostNotifications ? _self.canPostNotifications : canPostNotifications // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _OnboardingState extends OnboardingState {
  const _OnboardingState({ List<Uri> iconUris = const <Uri>[], this.iconsLoaded = false, this.isAndroidPermissionsSupported = false, this.canRequestPackageInstalls = false, this.canPostNotifications = true}): _iconUris = iconUris,super._();
  

 final  List<Uri> _iconUris;
@override@JsonKey() List<Uri> get iconUris {
  if (_iconUris is EqualUnmodifiableListView) return _iconUris;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_iconUris);
}

@override@JsonKey() final  bool iconsLoaded;
@override@JsonKey() final  bool isAndroidPermissionsSupported;
@override@JsonKey() final  bool canRequestPackageInstalls;
@override@JsonKey() final  bool canPostNotifications;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingStateCopyWith<_OnboardingState> get copyWith => __$OnboardingStateCopyWithImpl<_OnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingState&&const DeepCollectionEquality().equals(other.iconUris, _iconUris)&&(identical(other.iconsLoaded, iconsLoaded) || other.iconsLoaded == iconsLoaded)&&(identical(other.isAndroidPermissionsSupported, isAndroidPermissionsSupported) || other.isAndroidPermissionsSupported == isAndroidPermissionsSupported)&&(identical(other.canRequestPackageInstalls, canRequestPackageInstalls) || other.canRequestPackageInstalls == canRequestPackageInstalls)&&(identical(other.canPostNotifications, canPostNotifications) || other.canPostNotifications == canPostNotifications));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_iconUris),iconsLoaded,isAndroidPermissionsSupported,canRequestPackageInstalls,canPostNotifications);
}

@override
String toString() {
    return 'OnboardingState(iconUris: $iconUris, iconsLoaded: $iconsLoaded, isAndroidPermissionsSupported: $isAndroidPermissionsSupported, canRequestPackageInstalls: $canRequestPackageInstalls, canPostNotifications: $canPostNotifications)';
}


}

/// @nodoc
abstract mixin class _$OnboardingStateCopyWith<$Res> implements $OnboardingStateCopyWith<$Res> {
  factory _$OnboardingStateCopyWith(_OnboardingState value, $Res Function(_OnboardingState) _then) = __$OnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 List<Uri> iconUris, bool iconsLoaded, bool isAndroidPermissionsSupported, bool canRequestPackageInstalls, bool canPostNotifications
});




}
/// @nodoc
class __$OnboardingStateCopyWithImpl<$Res>
    implements _$OnboardingStateCopyWith<$Res> {
  __$OnboardingStateCopyWithImpl(this._self, this._then);

  final _OnboardingState _self;
  final $Res Function(_OnboardingState) _then;

/// Create a copy of OnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? iconUris = null,Object? iconsLoaded = null,Object? isAndroidPermissionsSupported = null,Object? canRequestPackageInstalls = null,Object? canPostNotifications = null,}) {
  return _then(_OnboardingState(
iconUris: null == iconUris ? _self._iconUris : iconUris // ignore: cast_nullable_to_non_nullable
as List<Uri>,iconsLoaded: null == iconsLoaded ? _self.iconsLoaded : iconsLoaded // ignore: cast_nullable_to_non_nullable
as bool,isAndroidPermissionsSupported: null == isAndroidPermissionsSupported ? _self.isAndroidPermissionsSupported : isAndroidPermissionsSupported // ignore: cast_nullable_to_non_nullable
as bool,canRequestPackageInstalls: null == canRequestPackageInstalls ? _self.canRequestPackageInstalls : canRequestPackageInstalls // ignore: cast_nullable_to_non_nullable
as bool,canPostNotifications: null == canPostNotifications ? _self.canPostNotifications : canPostNotifications // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
