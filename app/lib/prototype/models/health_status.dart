import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_status.freezed.dart';
part 'health_status.g.dart';

/// Health check response returned by `GET /api/v1/health`.
@freezed
abstract class HealthStatus with _$HealthStatus {
  const new _();

  const factory({required String status}) = _HealthStatus;

  factory fromJson(Map<String, Object?> json) => _$HealthStatusFromJson(json);

  /// Whether the server reported an `"ok"` status.
  bool get isHealthy => status == "ok";
}
