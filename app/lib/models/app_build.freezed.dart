// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_build.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppBuild {


/// Create a copy of AppBuild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppBuildCopyWith<AppBuild> get copyWith => _$AppBuildCopyWithImpl<AppBuild>(this as AppBuild, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppBuild;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppBuild&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appId, _this.appId) || other.appId == _this.appId)&&(identical(other.versionName, _this.versionName) || other.versionName == _this.versionName)&&(identical(other.versionCode, _this.versionCode) || other.versionCode == _this.versionCode)&&(identical(other.architecture, _this.architecture) || other.architecture == _this.architecture)&&(identical(other.filename, _this.filename) || other.filename == _this.filename)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppBuild;
  return Object.hash(runtimeType,_this.id,_this.appId,_this.versionName,_this.versionCode,_this.architecture,_this.filename,_this.size,_this.createdAt);
}

@override
String toString() {
  final _this = this as AppBuild;
  return 'AppBuild(id: ${_this.id}, appId: ${_this.appId}, versionName: ${_this.versionName}, versionCode: ${_this.versionCode}, architecture: ${_this.architecture}, filename: ${_this.filename}, size: ${_this.size}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AppBuildCopyWith<$Res>  {
  factory $AppBuildCopyWith(AppBuild value, $Res Function(AppBuild) _then) = _$AppBuildCopyWithImpl;
@useResult
$Res call({
 String id, String appId, String versionName, int versionCode, String architecture, String filename, int size,@UtcDateTimeConverter() DateTime createdAt
});




}
/// @nodoc
class _$AppBuildCopyWithImpl<$Res>
    implements $AppBuildCopyWith<$Res> {
  _$AppBuildCopyWithImpl(this._self, this._then);

  final AppBuild _self;
  final $Res Function(AppBuild) _then;

/// Create a copy of AppBuild
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appId = null,Object? versionName = null,Object? versionCode = null,Object? architecture = null,Object? filename = null,Object? size = null,Object? createdAt = null,}) {
  return _then(AppBuild(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appId: null == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String,versionName: null == versionName ? _self.versionName : versionName // ignore: cast_nullable_to_non_nullable
as String,versionCode: null == versionCode ? _self.versionCode : versionCode // ignore: cast_nullable_to_non_nullable
as int,architecture: null == architecture ? _self.architecture : architecture // ignore: cast_nullable_to_non_nullable
as String,filename: null == filename ? _self.filename : filename // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



// dart format on
