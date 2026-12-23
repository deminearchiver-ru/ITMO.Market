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
mixin _$AppBuild implements DiagnosticableTreeMixin {

/// Build UUID.
 String get id;/// Parent application UUID.
 String get appId;/// Human-readable version string (for example `"3.4.0"`).
 String get versionName;/// Monotonic Android integer version code used for update comparisons.
 int get versionCode;/// Target ABI identifier (for example `"arm64-v8a"`, `"armeabi-v7a"`, or
/// `"universal"`).
 String get architecture;/// Stored APK file name on the server (wire key `filename`).
@JsonKey(name: "filename") String get fileName;/// APK size in bytes (wire key `size`).
@JsonKey(name: "size") int get sizeInBytes;/// UTC timestamp when the build was uploaded.
@UtcDateTimeConverter() DateTime get createdAt;
/// Create a copy of AppBuild
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppBuildCopyWith<AppBuild> get copyWith => _$AppBuildCopyWithImpl<AppBuild>(this as AppBuild, _$identity);

  /// Serializes this AppBuild to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as AppBuild;
  properties
    ..add(DiagnosticsProperty('type', 'AppBuild'))
    ..add(DiagnosticsProperty('id', _this.id))..add(DiagnosticsProperty('appId', _this.appId))..add(DiagnosticsProperty('versionName', _this.versionName))..add(DiagnosticsProperty('versionCode', _this.versionCode))..add(DiagnosticsProperty('architecture', _this.architecture))..add(DiagnosticsProperty('fileName', _this.fileName))..add(DiagnosticsProperty('sizeInBytes', _this.sizeInBytes))..add(DiagnosticsProperty('createdAt', _this.createdAt));
}

@override
bool operator ==(Object other) {
  final _this = this as AppBuild;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppBuild&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.appId, _this.appId) || other.appId == _this.appId)&&(identical(other.versionName, _this.versionName) || other.versionName == _this.versionName)&&(identical(other.versionCode, _this.versionCode) || other.versionCode == _this.versionCode)&&(identical(other.architecture, _this.architecture) || other.architecture == _this.architecture)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.sizeInBytes, _this.sizeInBytes) || other.sizeInBytes == _this.sizeInBytes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppBuild;
  return Object.hash(runtimeType,_this.id,_this.appId,_this.versionName,_this.versionCode,_this.architecture,_this.fileName,_this.sizeInBytes,_this.createdAt);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as AppBuild;
  return 'AppBuild(id: ${_this.id}, appId: ${_this.appId}, versionName: ${_this.versionName}, versionCode: ${_this.versionCode}, architecture: ${_this.architecture}, fileName: ${_this.fileName}, sizeInBytes: ${_this.sizeInBytes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AppBuildCopyWith<$Res>  {
  factory $AppBuildCopyWith(AppBuild value, $Res Function(AppBuild) _then) = _$AppBuildCopyWithImpl;
@useResult
$Res call({
 String id, String appId, String versionName, int versionCode, String architecture,@JsonKey(name: "filename") String fileName,@JsonKey(name: "size") int sizeInBytes,@UtcDateTimeConverter() DateTime createdAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? appId = null,Object? versionName = null,Object? versionCode = null,Object? architecture = null,Object? fileName = null,Object? sizeInBytes = null,Object? createdAt = null,}) {
  return _then(AppBuild(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appId: null == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String,versionName: null == versionName ? _self.versionName : versionName // ignore: cast_nullable_to_non_nullable
as String,versionCode: null == versionCode ? _self.versionCode : versionCode // ignore: cast_nullable_to_non_nullable
as int,architecture: null == architecture ? _self.architecture : architecture // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sizeInBytes: null == sizeInBytes ? _self.sizeInBytes : sizeInBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AppBuild with DiagnosticableTreeMixin implements AppBuild {
  const _AppBuild({required this.id, required this.appId, required this.versionName, required this.versionCode, required this.architecture, @JsonKey(name: "filename") required this.fileName, @JsonKey(name: "size") required this.sizeInBytes, @UtcDateTimeConverter() required this.createdAt});
  factory _AppBuild.fromJson(Map<String, dynamic> json) => _$AppBuildFromJson(json);

/// Build UUID.
@override final  String id;
/// Parent application UUID.
@override final  String appId;
/// Human-readable version string (for example `"3.4.0"`).
@override final  String versionName;
/// Monotonic Android integer version code used for update comparisons.
@override final  int versionCode;
/// Target ABI identifier (for example `"arm64-v8a"`, `"armeabi-v7a"`, or
/// `"universal"`).
@override final  String architecture;
/// Stored APK file name on the server (wire key `filename`).
@override@JsonKey(name: "filename") final  String fileName;
/// APK size in bytes (wire key `size`).
@override@JsonKey(name: "size") final  int sizeInBytes;
/// UTC timestamp when the build was uploaded.
@override@UtcDateTimeConverter() final  DateTime createdAt;

/// Create a copy of AppBuild
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppBuildCopyWith<_AppBuild> get copyWith => __$AppBuildCopyWithImpl<_AppBuild>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppBuildToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppBuild'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('appId', appId))..add(DiagnosticsProperty('versionName', versionName))..add(DiagnosticsProperty('versionCode', versionCode))..add(DiagnosticsProperty('architecture', architecture))..add(DiagnosticsProperty('fileName', fileName))..add(DiagnosticsProperty('sizeInBytes', sizeInBytes))..add(DiagnosticsProperty('createdAt', createdAt));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppBuild&&(identical(other.id, id) || other.id == id)&&(identical(other.appId, appId) || other.appId == appId)&&(identical(other.versionName, versionName) || other.versionName == versionName)&&(identical(other.versionCode, versionCode) || other.versionCode == versionCode)&&(identical(other.architecture, architecture) || other.architecture == architecture)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.sizeInBytes, sizeInBytes) || other.sizeInBytes == sizeInBytes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,appId,versionName,versionCode,architecture,fileName,sizeInBytes,createdAt);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppBuild(id: $id, appId: $appId, versionName: $versionName, versionCode: $versionCode, architecture: $architecture, fileName: $fileName, sizeInBytes: $sizeInBytes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AppBuildCopyWith<$Res> implements $AppBuildCopyWith<$Res> {
  factory _$AppBuildCopyWith(_AppBuild value, $Res Function(_AppBuild) _then) = __$AppBuildCopyWithImpl;
@override @useResult
$Res call({
 String id, String appId, String versionName, int versionCode, String architecture,@JsonKey(name: "filename") String fileName,@JsonKey(name: "size") int sizeInBytes,@UtcDateTimeConverter() DateTime createdAt
});




}
/// @nodoc
class __$AppBuildCopyWithImpl<$Res>
    implements _$AppBuildCopyWith<$Res> {
  __$AppBuildCopyWithImpl(this._self, this._then);

  final _AppBuild _self;
  final $Res Function(_AppBuild) _then;

/// Create a copy of AppBuild
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? appId = null,Object? versionName = null,Object? versionCode = null,Object? architecture = null,Object? fileName = null,Object? sizeInBytes = null,Object? createdAt = null,}) {
  return _then(_AppBuild(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,appId: null == appId ? _self.appId : appId // ignore: cast_nullable_to_non_nullable
as String,versionName: null == versionName ? _self.versionName : versionName // ignore: cast_nullable_to_non_nullable
as String,versionCode: null == versionCode ? _self.versionCode : versionCode // ignore: cast_nullable_to_non_nullable
as int,architecture: null == architecture ? _self.architecture : architecture // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,sizeInBytes: null == sizeInBytes ? _self.sizeInBytes : sizeInBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
