// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_build.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppBuild _$AppBuildFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_AppBuild',
  json,
  ($checkedConvert) {
    final val = _AppBuild(
      id: $checkedConvert('id', (v) => v as String),
      appId: $checkedConvert('app_id', (v) => v as String),
      versionName: $checkedConvert('version_name', (v) => v as String),
      versionCode: $checkedConvert('version_code', (v) => (v as num).toInt()),
      architecture: $checkedConvert('architecture', (v) => v as String),
      fileName: $checkedConvert('filename', (v) => v as String),
      sizeInBytes: $checkedConvert('size', (v) => (v as num).toInt()),
      createdAt: $checkedConvert(
        'created_at',
        (v) => const UtcDateTimeConverter().fromJson(v as String),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'appId': 'app_id',
    'versionName': 'version_name',
    'versionCode': 'version_code',
    'fileName': 'filename',
    'sizeInBytes': 'size',
    'createdAt': 'created_at',
  },
);

Map<String, dynamic> _$AppBuildToJson(_AppBuild instance) => <String, dynamic>{
  'id': instance.id,
  'app_id': instance.appId,
  'version_name': instance.versionName,
  'version_code': instance.versionCode,
  'architecture': instance.architecture,
  'filename': instance.fileName,
  'size': instance.sizeInBytes,
  'created_at': const UtcDateTimeConverter().toJson(instance.createdAt),
};
