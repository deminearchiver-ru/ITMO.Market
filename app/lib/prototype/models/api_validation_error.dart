import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_validation_error.freezed.dart';
part 'api_validation_error.g.dart';

/// Validation error entry returned inside FastAPI's HTTP 422 `detail` array.
///
/// Mirrors FastAPI's OpenAPI `ValidationError` schema.
@freezed
abstract class ApiValidationError with _$ApiValidationError {
  const new _();

  const factory({
    /// Path segments (`String` field names or `int` indices) pointing to the
    /// invalid input value (wire key `loc`).
    @JsonKey(name: "loc") required List<Object> location,

    /// Human-readable validation error message (wire key `msg`).
    @JsonKey(name: "msg") required String message,

    /// Machine-readable Pydantic validation error type (for example
    /// `"uuid_parsing"` or `"missing"`).
    required String type,

    /// Rejected input value echoed by Pydantic, if present.
    Object? input,

    /// Additional structured error context emitted by Pydantic (wire key
    /// `ctx`), if present.
    @JsonKey(name: "ctx") Map<String, Object?>? context,
  }) = _ApiValidationError;

  factory fromJson(Map<String, Object?> json) =>
      _$ApiValidationErrorFromJson(json);

  /// Dot-delimited field location path (for example `"query.limit"`).
  String get locationPath => location.join(".");
}
