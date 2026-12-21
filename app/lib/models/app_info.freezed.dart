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
mixin _$AppInfo {


/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInfoCopyWith<AppInfo> get copyWith => _$AppInfoCopyWithImpl<AppInfo>(this as AppInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.descriptionShort, _this.descriptionShort) || other.descriptionShort == _this.descriptionShort)&&(identical(other.descriptionFull, _this.descriptionFull) || other.descriptionFull == _this.descriptionFull)&&(identical(other.ageRating, _this.ageRating) || other.ageRating == _this.ageRating)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.developer, _this.developer) || other.developer == _this.developer)&&(identical(other.packageName, _this.packageName) || other.packageName == _this.packageName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppInfo;
  return Object.hash(runtimeType,_this.id,_this.name,_this.descriptionShort,_this.descriptionFull,_this.ageRating,_this.categoryId,_this.developer,_this.packageName);
}

@override
String toString() {
  final _this = this as AppInfo;
  return 'AppInfo(id: ${_this.id}, name: ${_this.name}, descriptionShort: ${_this.descriptionShort}, descriptionFull: ${_this.descriptionFull}, ageRating: ${_this.ageRating}, categoryId: ${_this.categoryId}, developer: ${_this.developer}, packageName: ${_this.packageName})';
}


}

/// @nodoc
abstract mixin class $AppInfoCopyWith<$Res>  {
  factory $AppInfoCopyWith(AppInfo value, $Res Function(AppInfo) _then) = _$AppInfoCopyWithImpl;
@useResult
$Res call({
 String id, String name, String descriptionShort, String descriptionFull, int ageRating, String categoryId, String developer, String packageName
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? descriptionShort = null,Object? descriptionFull = null,Object? ageRating = null,Object? categoryId = null,Object? developer = null,Object? packageName = null,}) {
  return _then(AppInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,descriptionShort: null == descriptionShort ? _self.descriptionShort : descriptionShort // ignore: cast_nullable_to_non_nullable
as String,descriptionFull: null == descriptionFull ? _self.descriptionFull : descriptionFull // ignore: cast_nullable_to_non_nullable
as String,ageRating: null == ageRating ? _self.ageRating : ageRating // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,developer: null == developer ? _self.developer : developer // ignore: cast_nullable_to_non_nullable
as String,packageName: null == packageName ? _self.packageName : packageName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



// dart format on
