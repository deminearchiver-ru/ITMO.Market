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

@JsonKey(name: "loc") List<Object> get location;@JsonKey(name: "msg") String get message; String get type; Object? get input;@JsonKey(name: "ctx") Map<String, Object?>? get context;
/// Create a copy of ApiValidationError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApiValidationErrorCopyWith<ApiValidationError> get copyWith => _$ApiValidationErrorCopyWithImpl<ApiValidationError>(this as ApiValidationError, _$identity);

  /// Serializes this ApiValidationError to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApiValidationError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApiValidationError&&const DeepCollectionEquality().equals(other.location, _this.location)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.input, _this.input)&&const DeepCollectionEquality().equals(other.context, _this.context));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApiValidationError;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.location),_this.message,_this.type,const DeepCollectionEquality().hash(_this.input),const DeepCollectionEquality().hash(_this.context));
}

@override
String toString() {
  final _this = this as ApiValidationError;
  return 'ApiValidationError(location: ${_this.location}, message: ${_this.message}, type: ${_this.type}, input: ${_this.input}, context: ${_this.context})';
}


}

/// @nodoc
abstract mixin class $ApiValidationErrorCopyWith<$Res>  {
  factory $ApiValidationErrorCopyWith(ApiValidationError value, $Res Function(ApiValidationError) _then) = _$ApiValidationErrorCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "loc") List<Object> location,@JsonKey(name: "msg") String message, String type, Object? input,@JsonKey(name: "ctx") Map<String, Object?>? context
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
@pragma('vm:prefer-inline') @override $Res call({Object? location = null,Object? message = null,Object? type = null,Object? input = freezed,Object? context = freezed,}) {
  return _then(ApiValidationError(
location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as List<Object>,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,input: freezed == input ? _self.input : input ,context: freezed == context ? _self.context : context // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ApiValidationError extends ApiValidationError {
  const _ApiValidationError({@JsonKey(name: "loc") required  List<Object> location, @JsonKey(name: "msg") required this.message, required this.type, this.input, @JsonKey(name: "ctx")  Map<String, Object?>? context}): _location = location,_context = context,super._();
  factory _ApiValidationError.fromJson(Map<String, dynamic> json) => _$ApiValidationErrorFromJson(json);

 final  List<Object> _location;
@override@JsonKey(name: "loc") List<Object> get location {
  if (_location is EqualUnmodifiableListView) return _location;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_location);
}

@override@JsonKey(name: "msg") final  String message;
@override final  String type;
@override final  Object? input;
 final  Map<String, Object?>? _context;
@override@JsonKey(name: "ctx") Map<String, Object?>? get context {
  final value = _context;
  if (value == null) return null;
  if (_context is EqualUnmodifiableMapView) return _context;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of ApiValidationError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApiValidationErrorCopyWith<_ApiValidationError> get copyWith => __$ApiValidationErrorCopyWithImpl<_ApiValidationError>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApiValidationErrorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApiValidationError&&const DeepCollectionEquality().equals(other.location, _location)&&(identical(other.message, message) || other.message == message)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.input, input)&&const DeepCollectionEquality().equals(other.context, _context));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_location),message,type,const DeepCollectionEquality().hash(input),const DeepCollectionEquality().hash(_context));
}

@override
String toString() {
    return 'ApiValidationError(location: $location, message: $message, type: $type, input: $input, context: $context)';
}


}

/// @nodoc
abstract mixin class _$ApiValidationErrorCopyWith<$Res> implements $ApiValidationErrorCopyWith<$Res> {
  factory _$ApiValidationErrorCopyWith(_ApiValidationError value, $Res Function(_ApiValidationError) _then) = __$ApiValidationErrorCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: "loc") List<Object> location,@JsonKey(name: "msg") String message, String type, Object? input,@JsonKey(name: "ctx") Map<String, Object?>? context
});




}
/// @nodoc
class __$ApiValidationErrorCopyWithImpl<$Res>
    implements _$ApiValidationErrorCopyWith<$Res> {
  __$ApiValidationErrorCopyWithImpl(this._self, this._then);

  final _ApiValidationError _self;
  final $Res Function(_ApiValidationError) _then;

/// Create a copy of ApiValidationError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? location = null,Object? message = null,Object? type = null,Object? input = freezed,Object? context = freezed,}) {
  return _then(_ApiValidationError(
location: null == location ? _self._location : location // ignore: cast_nullable_to_non_nullable
as List<Object>,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,input: freezed == input ? _self.input : input ,context: freezed == context ? _self._context : context // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>?,
  ));
}


}

// dart format on
