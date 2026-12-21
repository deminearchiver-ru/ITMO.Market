import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_validation_error.freezed.dart';
part 'api_validation_error.g.dart';

/// Validation error entry returned inside FastAPI's HTTP 422 `detail` array.
@freezed
@JsonSerializable()
class const ApiValidationError({
  required final List<Object> loc,
  required final String msg,
  required final String type,
  final Object? input,
  final Map<String, Object?>? ctx,
}) with _$ApiValidationError {
  factory fromJson(Map<String, Object?> json) =>
      _$ApiValidationErrorFromJson(json);

  Map<String, Object?> toJson() => _$ApiValidationErrorToJson(this);

  /// Dot-delimited field location (for example `"query.limit"`).
  String get location => loc.join(".");
}
