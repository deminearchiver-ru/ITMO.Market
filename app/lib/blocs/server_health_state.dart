part of 'server_health_cubit.dart';

/// Connectivity/readiness status for [ServerHealthCubit].
enum ServerHealthStatus { initial, checking, healthy, unhealthy }

/// State managed by [ServerHealthCubit].
@freezed
abstract class ServerHealthState with _$ServerHealthState {
  const new _();

  const factory({
    @Default(ServerHealthStatus.initial) ServerHealthStatus status,
    HealthStatus? health,
    VendingException? error,
  }) = _ServerHealthState;

  /// Whether a health check is currently running.
  bool get isChecking => status == .checking;

  /// Whether the last health check succeeded with `"ok"`.
  bool get isHealthy => status == .healthy;
}
