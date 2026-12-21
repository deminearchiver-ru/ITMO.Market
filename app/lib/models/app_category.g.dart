// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppCategory _$AppCategoryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppCategory', json, ($checkedConvert) {
      final val = AppCategory(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        appsCount: $checkedConvert('apps_count', (v) => (v as num).toInt()),
      );
      return val;
    }, fieldKeyMap: const {'appsCount': 'apps_count'});

Map<String, dynamic> _$AppCategoryToJson(AppCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'apps_count': instance.appsCount,
    };
