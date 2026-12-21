import 'package:app/models/models.dart';
import 'package:app/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
          status: health.isOk ? .healthy : .unhealthy,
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
