import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_validation_error.freezed.dart';
part 'api_validation_error.g.dart';

/// Validation error entry returned inside FastAPI's HTTP 422 `detail` array.
@freezed
abstract class ApiValidationError with _$ApiValidationError {
  const new _();

  const factory({
    @JsonKey(name: "loc") required List<Object> location,
    @JsonKey(name: "msg") required String message,
    required String type,
    Object? input,
    @JsonKey(name: "ctx") Map<String, Object?>? context,
  }) = _ApiValidationError;

  factory fromJson(Map<String, Object?> json) =>
      _$ApiValidationErrorFromJson(json);

  /// Dot-delimited field location path (for example `"query.limit"`).
  String get locationPath => location.join(".");
}
