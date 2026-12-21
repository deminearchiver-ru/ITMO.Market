// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'server_health_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ServerHealthState {

 ServerHealthStatus get status; HealthStatus? get health; VendingException? get error;
/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerHealthStateCopyWith<ServerHealthState> get copyWith => _$ServerHealthStateCopyWithImpl<ServerHealthState>(this as ServerHealthState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerHealthState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerHealthState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.health, _this.health) || other.health == _this.health)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as ServerHealthState;
  return Object.hash(runtimeType,_this.status,_this.health,_this.error);
}

@override
String toString() {
  final _this = this as ServerHealthState;
  return 'ServerHealthState(status: ${_this.status}, health: ${_this.health}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $ServerHealthStateCopyWith<$Res>  {
  factory $ServerHealthStateCopyWith(ServerHealthState value, $Res Function(ServerHealthState) _then) = _$ServerHealthStateCopyWithImpl;
@useResult
$Res call({
 ServerHealthStatus status, HealthStatus? health, VendingException? error
});


$HealthStatusCopyWith<$Res>? get health;

}
/// @nodoc
class _$ServerHealthStateCopyWithImpl<$Res>
    implements $ServerHealthStateCopyWith<$Res> {
  _$ServerHealthStateCopyWithImpl(this._self, this._then);

  final ServerHealthState _self;
  final $Res Function(ServerHealthState) _then;

/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? health = freezed,Object? error = freezed,}) {
  return _then(ServerHealthState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ServerHealthStatus,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as HealthStatus?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,
  ));
}
/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthStatusCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $HealthStatusCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}



/// @nodoc


class _ServerHealthState extends ServerHealthState {
  const _ServerHealthState({this.status = ServerHealthStatus.initial, this.health, this.error}): super._();
  

@override@JsonKey() final  ServerHealthStatus status;
@override final  HealthStatus? health;
@override final  VendingException? error;

/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerHealthStateCopyWith<_ServerHealthState> get copyWith => __$ServerHealthStateCopyWithImpl<_ServerHealthState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerHealthState&&(identical(other.status, status) || other.status == status)&&(identical(other.health, health) || other.health == health)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,health,error);
}

@override
String toString() {
    return 'ServerHealthState(status: $status, health: $health, error: $error)';
}


}

/// @nodoc
abstract mixin class _$ServerHealthStateCopyWith<$Res> implements $ServerHealthStateCopyWith<$Res> {
  factory _$ServerHealthStateCopyWith(_ServerHealthState value, $Res Function(_ServerHealthState) _then) = __$ServerHealthStateCopyWithImpl;
@override @useResult
$Res call({
 ServerHealthStatus status, HealthStatus? health, VendingException? error
});


@override $HealthStatusCopyWith<$Res>? get health;

}
/// @nodoc
class __$ServerHealthStateCopyWithImpl<$Res>
    implements _$ServerHealthStateCopyWith<$Res> {
  __$ServerHealthStateCopyWithImpl(this._self, this._then);

  final _ServerHealthState _self;
  final $Res Function(_ServerHealthState) _then;

/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? health = freezed,Object? error = freezed,}) {
  return _then(_ServerHealthState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ServerHealthStatus,health: freezed == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as HealthStatus?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as VendingException?,
  ));
}

/// Create a copy of ServerHealthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HealthStatusCopyWith<$Res>? get health {
    if (_self.health == null) {
    return null;
  }

  return $HealthStatusCopyWith<$Res>(_self.health!, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}

// dart format on
