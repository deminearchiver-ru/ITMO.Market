// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppInfo implements DiagnosticableTreeMixin {

/// Application UUID.
 String get id;/// Display title of the application.
 String get name;/// Short summary displayed in catalog listings (wire key
/// `description_short`).
@JsonKey(name: "description_short") String get shortDescription;/// Full multi-paragraph application description (wire key
/// `description_full`).
@JsonKey(name: "description_full") String get fullDescription;/// Minimum recommended age in years (`0..18` on server creation/update).
 int get ageRating;/// UUID of the category this application belongs to.
 String get categoryId;/// Publisher or developer display name.
 String get developer;/// Unique Android application package ID (for example
/// `"ru.itmo.myitmo"`).
 String get packageName;
/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInfoCopyWith<AppInfo> get copyWith => _$AppInfoCopyWithImpl<AppInfo>(this as AppInfo, _$identity);

  /// Serializes this AppInfo to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as AppInfo;
  properties
    ..add(DiagnosticsProperty('type', 'AppInfo'))
    ..add(DiagnosticsProperty('id', _this.id))..add(DiagnosticsProperty('name', _this.name))..add(DiagnosticsProperty('shortDescription', _this.shortDescription))..add(DiagnosticsProperty('fullDescription', _this.fullDescription))..add(DiagnosticsProperty('ageRating', _this.ageRating))..add(DiagnosticsProperty('categoryId', _this.categoryId))..add(DiagnosticsProperty('developer', _this.developer))..add(DiagnosticsProperty('packageName', _this.packageName));
}

@override
bool operator ==(Object other) {
  final _this = this as AppInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.shortDescription, _this.shortDescription) || other.shortDescription == _this.shortDescription)&&(identical(other.fullDescription, _this.fullDescription) || other.fullDescription == _this.fullDescription)&&(identical(other.ageRating, _this.ageRating) || other.ageRating == _this.ageRating)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.developer, _this.developer) || other.developer == _this.developer)&&(identical(other.packageName, _this.packageName) || other.packageName == _this.packageName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppInfo;
  return Object.hash(runtimeType,_this.id,_this.name,_this.shortDescription,_this.fullDescription,_this.ageRating,_this.categoryId,_this.developer,_this.packageName);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as AppInfo;
  return 'AppInfo(id: ${_this.id}, name: ${_this.name}, shortDescription: ${_this.shortDescription}, fullDescription: ${_this.fullDescription}, ageRating: ${_this.ageRating}, categoryId: ${_this.categoryId}, developer: ${_this.developer}, packageName: ${_this.packageName})';
}


}

/// @nodoc
abstract mixin class $AppInfoCopyWith<$Res>  {
  factory $AppInfoCopyWith(AppInfo value, $Res Function(AppInfo) _then) = _$AppInfoCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(name: "description_short") String shortDescription,@JsonKey(name: "description_full") String fullDescription, int ageRating, String categoryId, String developer, String packageName
});




}
/// @nodoc
class _$AppInfoCopyWithImpl<$Res>
    implements $AppInfoCopyWith<$Res> {
  _$AppInfoCopyWithImpl(this._self, this._then);

  final AppInfo _self;
  final $Res Function(AppInfo) _then;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? shortDescription = null,Object? fullDescription = null,Object? ageRating = null,Object? categoryId = null,Object? developer = null,Object? packageName = null,}) {
  return _then(AppInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,fullDescription: null == fullDescription ? _self.fullDescription : fullDescription // ignore: cast_nullable_to_non_nullable
as String,ageRating: null == ageRating ? _self.ageRating : ageRating // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,developer: null == developer ? _self.developer : developer // ignore: cast_nullable_to_non_nullable
as String,packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AppInfo extends AppInfo with DiagnosticableTreeMixin {
  const _AppInfo({required this.id, required this.name, @JsonKey(name: "description_short") required this.shortDescription, @JsonKey(name: "description_full") required this.fullDescription, required this.ageRating, required this.categoryId, required this.developer, required this.packageName}): super._();
  factory _AppInfo.fromJson(Map<String, dynamic> json) => _$AppInfoFromJson(json);

/// Application UUID.
@override final  String id;
/// Display title of the application.
@override final  String name;
/// Short summary displayed in catalog listings (wire key
/// `description_short`).
@override@JsonKey(name: "description_short") final  String shortDescription;
/// Full multi-paragraph application description (wire key
/// `description_full`).
@override@JsonKey(name: "description_full") final  String fullDescription;
/// Minimum recommended age in years (`0..18` on server creation/update).
@override final  int ageRating;
/// UUID of the category this application belongs to.
@override final  String categoryId;
/// Publisher or developer display name.
@override final  String developer;
/// Unique Android application package ID (for example
/// `"ru.itmo.myitmo"`).
@override final  String packageName;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppInfoCopyWith<_AppInfo> get copyWith => __$AppInfoCopyWithImpl<_AppInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppInfoToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppInfo'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('shortDescription', shortDescription))..add(DiagnosticsProperty('fullDescription', fullDescription))..add(DiagnosticsProperty('ageRating', ageRating))..add(DiagnosticsProperty('categoryId', categoryId))..add(DiagnosticsProperty('developer', developer))..add(DiagnosticsProperty('packageName', packageName));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.shortDescription, shortDescription) || other.shortDescription == shortDescription)&&(identical(other.fullDescription, fullDescription) || other.fullDescription == fullDescription)&&(identical(other.ageRating, ageRating) || other.ageRating == ageRating)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.developer, developer) || other.developer == developer)&&(identical(other.packageName, packageName) || other.packageName == packageName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,shortDescription,fullDescription,ageRating,categoryId,developer,packageName);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppInfo(id: $id, name: $name, shortDescription: $shortDescription, fullDescription: $fullDescription, ageRating: $ageRating, categoryId: $categoryId, developer: $developer, packageName: $packageName)';
}


}

/// @nodoc
abstract mixin class _$AppInfoCopyWith<$Res> implements $AppInfoCopyWith<$Res> {
  factory _$AppInfoCopyWith(_AppInfo value, $Res Function(_AppInfo) _then) = __$AppInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(name: "description_short") String shortDescription,@JsonKey(name: "description_full") String fullDescription, int ageRating, String categoryId, String developer, String packageName
});




}
/// @nodoc
class __$AppInfoCopyWithImpl<$Res>
    implements _$AppInfoCopyWith<$Res> {
  __$AppInfoCopyWithImpl(this._self, this._then);

  final _AppInfo _self;
  final $Res Function(_AppInfo) _then;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? shortDescription = null,Object? fullDescription = null,Object? ageRating = null,Object? categoryId = null,Object? developer = null,Object? packageName = null,}) {
  return _then(_AppInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,shortDescription: null == shortDescription ? _self.shortDescription : shortDescription // ignore: cast_nullable_to_non_nullable
as String,fullDescription: null == fullDescription ? _self.fullDescription : fullDescription // ignore: cast_nullable_to_non_nullable
as String,ageRating: null == ageRating ? _self.ageRating : ageRating // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,developer: null == developer ? _self.developer : developer // ignore: cast_nullable_to_non_nullable
as String,packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
