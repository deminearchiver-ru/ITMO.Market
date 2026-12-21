import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_validation_error.freezed.dart';
part 'api_validation_error.g.dart';

/// Validation error entry returned inside FastAPI's HTTP 422 `detail` array.
@freezed
abstract class ApiValidationError with _$ApiValidationError {
  const new _();

  const factory({
    required List<Object> loc,
    required String msg,
    required String type,
    Object? input,
    Map<String, Object?>? ctx,
  }) = _ApiValidationError;

  factory fromJson(Map<String, Object?> json) =>
      _$ApiValidationErrorFromJson(json);

  /// Dot-delimited field location (for example `"query.limit"`).
  String get location => loc.join(".");
}
