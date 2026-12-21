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
mixin _$AppCategory {


/// Create a copy of AppCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppCategoryCopyWith<AppCategory> get copyWith => _$AppCategoryCopyWithImpl<AppCategory>(this as AppCategory, _$identity);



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
String toString() {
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



// dart format on
