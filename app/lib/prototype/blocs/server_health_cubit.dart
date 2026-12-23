import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'server_health_cubit.freezed.dart';
part 'server_health_state.dart';

/// Checks server availability via `GET /api/v1/health`.
class ServerHealthCubit extends Cubit<ServerHealthState> {
  new({required this._appRepository}) : super(const ServerHealthState());

  final AppRepository _appRepository;

  /// Queries the server health endpoint and updates readiness state.
  Future<void> checkHealth() async {
    if (state.isChecking) return;
    emit(state.copyWith(status: .checking, error: null));
    try {
      final health = await _appRepository.checkHealth();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: health.isHealthy ? .healthy : .unhealthy,
          health: health,
          error: null,
        ),
      );
    } on VendingException catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: .unhealthy, error: error));
    }
  }
}
