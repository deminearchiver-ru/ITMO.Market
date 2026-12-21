// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_validation_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApiValidationError {


/// Create a copy of ApiValidationError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiValidationErrorCopyWith<ApiValidationError> get copyWith => _$ApiValidationErrorCopyWithImpl<ApiValidationError>(this as ApiValidationError, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ApiValidationError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiValidationError&&const DeepCollectionEquality().equals(other.loc, _this.loc)&&(identical(other.msg, _this.msg) || other.msg == _this.msg)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.input, _this.input)&&const DeepCollectionEquality().equals(other.ctx, _this.ctx));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiValidationError;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.loc),_this.msg,_this.type,const DeepCollectionEquality().hash(_this.input),const DeepCollectionEquality().hash(_this.ctx));
}

@override
String toString() {
  final _this = this as ApiValidationError;
  return 'ApiValidationError(loc: ${_this.loc}, msg: ${_this.msg}, type: ${_this.type}, input: ${_this.input}, ctx: ${_this.ctx})';
}


}

/// @nodoc
abstract mixin class $ApiValidationErrorCopyWith<$Res>  {
  factory $ApiValidationErrorCopyWith(ApiValidationError value, $Res Function(ApiValidationError) _then) = _$ApiValidationErrorCopyWithImpl;
@useResult
$Res call({
 List<Object> loc, String msg, String type, Object? input, Map<String, Object?>? ctx
});




}
/// @nodoc
class _$ApiValidationErrorCopyWithImpl<$Res>
    implements $ApiValidationErrorCopyWith<$Res> {
  _$ApiValidationErrorCopyWithImpl(this._self, this._then);

  final ApiValidationError _self;
  final $Res Function(ApiValidationError) _then;

/// Create a copy of ApiValidationError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loc = null,Object? msg = null,Object? type = null,Object? input = freezed,Object? ctx = freezed,}) {
  return _then(ApiValidationError(
loc: null == loc ? _self.loc : loc // ignore: cast_nullable_to_non_nullable
as List<Object>,msg: null == msg ? _self.msg : msg // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,input: freezed == input ? _self.input : input ,ctx: freezed == ctx ? _self.ctx : ctx // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}

}



// dart format on
