// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_install_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppInstallStatus implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus()';
}


}

/// @nodoc
class $AppInstallStatusCopyWith<$Res>  {
$AppInstallStatusCopyWith(AppInstallStatus _, $Res Function(AppInstallStatus) __);
}



/// @nodoc


class AppNotInstalled extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppNotInstalled(): super._();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.notInstalled'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppNotInstalled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.notInstalled()';
}


}




/// @nodoc


class AppDownloading extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppDownloading({required this.buildId, this.progress}): assert(progress == null || (progress >= 0.0 && progress <= 1.0), 'progress must be within 0.0..1.0'),super._();
  

/// UUID of the build currently being downloaded.
 final  String buildId;
/// Normalized download progress in `0.0..1.0`, or `null` when
/// indeterminate.
 final  double? progress;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppDownloadingCopyWith<AppDownloading> get copyWith => _$AppDownloadingCopyWithImpl<AppDownloading>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.downloading'))
    ..add(DiagnosticsProperty('buildId', buildId))..add(DiagnosticsProperty('progress', progress));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppDownloading&&(identical(other.buildId, buildId) || other.buildId == buildId)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,buildId,progress);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.downloading(buildId: $buildId, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $AppDownloadingCopyWith<$Res> implements $AppInstallStatusCopyWith<$Res> {
  factory $AppDownloadingCopyWith(AppDownloading value, $Res Function(AppDownloading) _then) = _$AppDownloadingCopyWithImpl;
@useResult
$Res call({
 String buildId, double? progress
});




}
/// @nodoc
class _$AppDownloadingCopyWithImpl<$Res>
    implements $AppDownloadingCopyWith<$Res> {
  _$AppDownloadingCopyWithImpl(this._self, this._then);

  final AppDownloading _self;
  final $Res Function(AppDownloading) _then;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? buildId = null,Object? progress = freezed,}) {
  return _then(AppDownloading(
buildId: null == buildId ? _self.buildId : buildId // ignore: cast_nullable_to_non_nullable
as String,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc


class AppDownloaded extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppDownloaded({required this.buildId, required this.apkUri}): super._();
  

/// UUID of the downloaded build.
 final  String buildId;
/// Local file or content URI pointing to the downloaded APK.
 final  Uri apkUri;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppDownloadedCopyWith<AppDownloaded> get copyWith => _$AppDownloadedCopyWithImpl<AppDownloaded>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.downloaded'))
    ..add(DiagnosticsProperty('buildId', buildId))..add(DiagnosticsProperty('apkUri', apkUri));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppDownloaded&&(identical(other.buildId, buildId) || other.buildId == buildId)&&(identical(other.apkUri, apkUri) || other.apkUri == apkUri));
}


@override
int get hashCode {
    return Object.hash(runtimeType,buildId,apkUri);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.downloaded(buildId: $buildId, apkUri: $apkUri)';
}


}

/// @nodoc
abstract mixin class $AppDownloadedCopyWith<$Res> implements $AppInstallStatusCopyWith<$Res> {
  factory $AppDownloadedCopyWith(AppDownloaded value, $Res Function(AppDownloaded) _then) = _$AppDownloadedCopyWithImpl;
@useResult
$Res call({
 String buildId, Uri apkUri
});




}
/// @nodoc
class _$AppDownloadedCopyWithImpl<$Res>
    implements $AppDownloadedCopyWith<$Res> {
  _$AppDownloadedCopyWithImpl(this._self, this._then);

  final AppDownloaded _self;
  final $Res Function(AppDownloaded) _then;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? buildId = null,Object? apkUri = null,}) {
  return _then(AppDownloaded(
buildId: null == buildId ? _self.buildId : buildId // ignore: cast_nullable_to_non_nullable
as String,apkUri: null == apkUri ? _self.apkUri : apkUri // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

/// @nodoc


class AppInstalling extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppInstalling({required this.buildId, this.progress}): assert(progress == null || (progress >= 0.0 && progress <= 1.0), 'progress must be within 0.0..1.0'),super._();
  

/// UUID of the build currently being installed.
 final  String buildId;
/// Normalized installation progress in `0.0..1.0`, or `null` when
/// indeterminate.
 final  double? progress;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallingCopyWith<AppInstalling> get copyWith => _$AppInstallingCopyWithImpl<AppInstalling>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.installing'))
    ..add(DiagnosticsProperty('buildId', buildId))..add(DiagnosticsProperty('progress', progress));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstalling&&(identical(other.buildId, buildId) || other.buildId == buildId)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,buildId,progress);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.installing(buildId: $buildId, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $AppInstallingCopyWith<$Res> implements $AppInstallStatusCopyWith<$Res> {
  factory $AppInstallingCopyWith(AppInstalling value, $Res Function(AppInstalling) _then) = _$AppInstallingCopyWithImpl;
@useResult
$Res call({
 String buildId, double? progress
});




}
/// @nodoc
class _$AppInstallingCopyWithImpl<$Res>
    implements $AppInstallingCopyWith<$Res> {
  _$AppInstallingCopyWithImpl(this._self, this._then);

  final AppInstalling _self;
  final $Res Function(AppInstalling) _then;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? buildId = null,Object? progress = freezed,}) {
  return _then(AppInstalling(
buildId: null == buildId ? _self.buildId : buildId // ignore: cast_nullable_to_non_nullable
as String,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc


class AppInstalled extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppInstalled({this.installedVersionName, this.installedVersionCode}): super._();
  

/// Human-readable installed version name, if reported by the host OS.
 final  String? installedVersionName;
/// Monotonic installed Android version code, if reported by the host OS.
 final  int? installedVersionCode;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstalledCopyWith<AppInstalled> get copyWith => _$AppInstalledCopyWithImpl<AppInstalled>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.installed'))
    ..add(DiagnosticsProperty('installedVersionName', installedVersionName))..add(DiagnosticsProperty('installedVersionCode', installedVersionCode));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstalled&&(identical(other.installedVersionName, installedVersionName) || other.installedVersionName == installedVersionName)&&(identical(other.installedVersionCode, installedVersionCode) || other.installedVersionCode == installedVersionCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,installedVersionName,installedVersionCode);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.installed(installedVersionName: $installedVersionName, installedVersionCode: $installedVersionCode)';
}


}

/// @nodoc
abstract mixin class $AppInstalledCopyWith<$Res> implements $AppInstallStatusCopyWith<$Res> {
  factory $AppInstalledCopyWith(AppInstalled value, $Res Function(AppInstalled) _then) = _$AppInstalledCopyWithImpl;
@useResult
$Res call({
 String? installedVersionName, int? installedVersionCode
});




}
/// @nodoc
class _$AppInstalledCopyWithImpl<$Res>
    implements $AppInstalledCopyWith<$Res> {
  _$AppInstalledCopyWithImpl(this._self, this._then);

  final AppInstalled _self;
  final $Res Function(AppInstalled) _then;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? installedVersionName = freezed,Object? installedVersionCode = freezed,}) {
  return _then(AppInstalled(
installedVersionName: freezed == installedVersionName ? _self.installedVersionName : installedVersionName // ignore: cast_nullable_to_non_nullable
as String?,installedVersionCode: freezed == installedVersionCode ? _self.installedVersionCode : installedVersionCode // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class AppUninstalling extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppUninstalling(): super._();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.uninstalling'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUninstalling);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.uninstalling()';
}


}




/// @nodoc


class AppInstallFailed extends AppInstallStatus with DiagnosticableTreeMixin {
  const AppInstallFailed({required this.message}): super._();
  

/// Human-readable error message describing the failure.
 final  String message;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInstallFailedCopyWith<AppInstallFailed> get copyWith => _$AppInstallFailedCopyWithImpl<AppInstallFailed>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInstallStatus.failed'))
    ..add(DiagnosticsProperty('message', message));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInstallFailed&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInstallStatus.failed(message: $message)';
}


}

/// @nodoc
abstract mixin class $AppInstallFailedCopyWith<$Res> implements $AppInstallStatusCopyWith<$Res> {
  factory $AppInstallFailedCopyWith(AppInstallFailed value, $Res Function(AppInstallFailed) _then) = _$AppInstallFailedCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AppInstallFailedCopyWithImpl<$Res>
    implements $AppInstallFailedCopyWith<$Res> {
  _$AppInstallFailedCopyWithImpl(this._self, this._then);

  final AppInstallFailed _self;
  final $Res Function(AppInstallFailed) _then;

/// Create a copy of AppInstallStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AppInstallFailed(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
