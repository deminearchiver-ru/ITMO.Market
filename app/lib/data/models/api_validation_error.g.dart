// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_validation_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApiValidationError _$ApiValidationErrorFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_ApiValidationError', json, ($checkedConvert) {
  final val = _ApiValidationError(
    location: $checkedConvert(
      'loc',
      (v) => (v as List<dynamic>).map((e) => e as Object).toList(),
    ),
    message: $checkedConvert('msg', (v) => v as String),
    type: $checkedConvert('type', (v) => v as String),
    input: $checkedConvert('input', (v) => v),
    context: $checkedConvert('ctx', (v) => v as Map<String, dynamic>?),
  );
  return val;
}, fieldKeyMap: const {'location': 'loc', 'message': 'msg', 'context': 'ctx'});

Map<String, dynamic> _$ApiValidationErrorToJson(_ApiValidationError instance) =>
    <String, dynamic>{
      'loc': instance.location,
      'msg': instance.message,
      'type': instance.type,
      'input': instance.input,
      'ctx': instance.context,
    };
