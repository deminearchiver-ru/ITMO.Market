// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppCategory implements DiagnosticableTreeMixin {

/// Category UUID.
 String get id;/// Display name shown in the storefront.
 String get name;/// Unique URL-safe slug passed to `GET /api/v1/apps/?category=<slug>`.
 String get slug;/// Number of applications currently assigned to this category.
 int get appsCount;
/// Create a copy of AppCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppCategoryCopyWith<AppCategory> get copyWith => _$AppCategoryCopyWithImpl<AppCategory>(this as AppCategory, _$identity);

  /// Serializes this AppCategory to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as AppCategory;
  properties
    ..add(DiagnosticsProperty('type', 'AppCategory'))
    ..add(DiagnosticsProperty('id', _this.id))..add(DiagnosticsProperty('name', _this.name))..add(DiagnosticsProperty('slug', _this.slug))..add(DiagnosticsProperty('appsCount', _this.appsCount));
}

@override
bool operator ==(Object other) {
  final _this = this as AppCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.appsCount, _this.appsCount) || other.appsCount == _this.appsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.slug,_this.appsCount);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as AppCategory;
  return 'AppCategory(id: ${_this.id}, name: ${_this.name}, slug: ${_this.slug}, appsCount: ${_this.appsCount})';
}


}

/// @nodoc
abstract mixin class $AppCategoryCopyWith<$Res>  {
  factory $AppCategoryCopyWith(AppCategory value, $Res Function(AppCategory) _then) = _$AppCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, String slug, int appsCount
});




}
/// @nodoc
class _$AppCategoryCopyWithImpl<$Res>
    implements $AppCategoryCopyWith<$Res> {
  _$AppCategoryCopyWithImpl(this._self, this._then);

  final AppCategory _self;
  final $Res Function(AppCategory) _then;

/// Create a copy of AppCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? appsCount = null,}) {
  return _then(AppCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,appsCount: null == appsCount ? _self.appsCount : appsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AppCategory with DiagnosticableTreeMixin implements AppCategory {
  const _AppCategory({required this.id, required this.name, required this.slug, required this.appsCount});
  factory _AppCategory.fromJson(Map<String, dynamic> json) => _$AppCategoryFromJson(json);

/// Category UUID.
@override final  String id;
/// Display name shown in the storefront.
@override final  String name;
/// Unique URL-safe slug passed to `GET /api/v1/apps/?category=<slug>`.
@override final  String slug;
/// Number of applications currently assigned to this category.
@override final  int appsCount;

/// Create a copy of AppCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppCategoryCopyWith<_AppCategory> get copyWith => __$AppCategoryCopyWithImpl<_AppCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppCategoryToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'AppCategory'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('name', name))..add(DiagnosticsProperty('slug', slug))..add(DiagnosticsProperty('appsCount', appsCount));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.appsCount, appsCount) || other.appsCount == appsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,slug,appsCount);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'AppCategory(id: $id, name: $name, slug: $slug, appsCount: $appsCount)';
}


}

/// @nodoc
abstract mixin class _$AppCategoryCopyWith<$Res> implements $AppCategoryCopyWith<$Res> {
  factory _$AppCategoryCopyWith(_AppCategory value, $Res Function(_AppCategory) _then) = __$AppCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String slug, int appsCount
});




}
/// @nodoc
class __$AppCategoryCopyWithImpl<$Res>
    implements _$AppCategoryCopyWith<$Res> {
  __$AppCategoryCopyWithImpl(this._self, this._then);

  final _AppCategory _self;
  final $Res Function(_AppCategory) _then;

/// Create a copy of AppCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? slug = null,Object? appsCount = null,}) {
  return _then(_AppCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,appsCount: null == appsCount ? _self.appsCount : appsCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
