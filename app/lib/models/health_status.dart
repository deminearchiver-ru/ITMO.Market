import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_status.freezed.dart';
part 'health_status.g.dart';

/// Health check response returned by `GET /api/v1/health`.
@freezed
@JsonSerializable()
class const HealthStatus({required final String status}) with _$HealthStatus {
  factory fromJson(Map<String, Object?> json) => _$HealthStatusFromJson(json);

  Map<String, Object?> toJson() => _$HealthStatusToJson(this);

  /// Whether the server reported an `"ok"` status.
  bool get isOk => status == "ok";
}
