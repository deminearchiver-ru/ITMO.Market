// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_validation_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiValidationError _$ApiValidationErrorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ApiValidationError', json, ($checkedConvert) {
      final val = ApiValidationError(
        loc: $checkedConvert(
          'loc',
          (v) => (v as List<dynamic>).map((e) => e as Object).toList(),
        ),
        msg: $checkedConvert('msg', (v) => v as String),
        type: $checkedConvert('type', (v) => v as String),
        input: $checkedConvert('input', (v) => v),
        ctx: $checkedConvert('ctx', (v) => v as Map<String, dynamic>?),
      );
      return val;
    });

Map<String, dynamic> _$ApiValidationErrorToJson(ApiValidationError instance) =>
    <String, dynamic>{
      'loc': instance.loc,
      'msg': instance.msg,
      'type': instance.type,
      'input': instance.input,
      'ctx': instance.ctx,
    };
