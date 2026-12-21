// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppInfo _$AppInfoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_AppInfo',
  json,
  ($checkedConvert) {
    final val = _AppInfo(
      id: $checkedConvert('id', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      shortDescription: $checkedConvert(
        'description_short',
        (v) => v as String,
      ),
      fullDescription: $checkedConvert('description_full', (v) => v as String),
      ageRating: $checkedConvert('age_rating', (v) => (v as num).toInt()),
      categoryId: $checkedConvert('category_id', (v) => v as String),
      developer: $checkedConvert('developer', (v) => v as String),
      packageName: $checkedConvert('package_name', (v) => v as String),
    );
    return val;
  },
  fieldKeyMap: const {
    'shortDescription': 'description_short',
    'fullDescription': 'description_full',
    'ageRating': 'age_rating',
    'categoryId': 'category_id',
    'packageName': 'package_name',
  },
);

Map<String, dynamic> _$AppInfoToJson(_AppInfo instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description_short': instance.shortDescription,
  'description_full': instance.fullDescription,
  'age_rating': instance.ageRating,
  'category_id': instance.categoryId,
  'developer': instance.developer,
  'package_name': instance.packageName,
};
