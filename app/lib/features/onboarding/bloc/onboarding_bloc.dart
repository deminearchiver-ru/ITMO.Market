import 'dart:math' as math;

import 'package:app/data/data.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_bloc.freezed.dart';
part 'onboarding_event.dart';
part 'onboarding_state.dart';

/// Coordinates data loading for the 3-step onboarding flow:
///
/// 1. Welcome step: fetches backend app icon URLs, shuffles them, and pads
///    with shuffled duplicates when fewer than `gridTileCount` icons exist.
/// 2. Permissions step: inspects and refreshes Android's "Install unknown apps"
///    permission via [PackageManagerRepository].
/// 3. Ready step: completes onboarding and enters the store.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  new({
    required this._appRepository,
    required this._packageManagerRepository,
    this._gridTileCount = 20,
    math.Random? random,
  }) : assert(_gridTileCount > 0, "gridTileCount must be positive"),
       _random = random ?? math.Random(),
       super(
         OnboardingState(
           isAndroidPermissionsSupported: _packageManagerRepository.isSupported,
           canRequestPackageInstalls: _packageManagerRepository
               .canRequestPackageInstalls(),
         ),
       ) {
    on<OnboardingStarted>(_onStarted);
    on<OnboardingPermissionStatusRefreshed>(_onPermissionStatusRefreshed);
    on<OnboardingInstallPermissionRequested>(_onInstallPermissionRequested);
  }

  final AppRepository _appRepository;
  final PackageManagerRepository _packageManagerRepository;
  final int _gridTileCount;
  final math.Random _random;

  Future<void> _onStarted(
    OnboardingStarted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(
      state.copyWith(
        isAndroidPermissionsSupported: _packageManagerRepository.isSupported,
        canRequestPackageInstalls: _packageManagerRepository
            .canRequestPackageInstalls(),
      ),
    );

    try {
      final page = await _appRepository.getApps(limit: 50, offset: 0);
      if (emit.isDone) return;
      final sourceUris = [
        for (final app in page.items) _appRepository.getIconUri(app.id),
      ];
      final shuffledGrid = _buildShuffledGridUris(sourceUris);
      emit(state.copyWith(iconUris: shuffledGrid, iconsLoaded: true));
    } on VendingException {
      if (emit.isDone) return;
      emit(state.copyWith(iconsLoaded: true));
    }
  }

  void _onPermissionStatusRefreshed(
    OnboardingPermissionStatusRefreshed event,
    Emitter<OnboardingState> emit,
  ) {
    emit(
      state.copyWith(
        isAndroidPermissionsSupported: _packageManagerRepository.isSupported,
        canRequestPackageInstalls: _packageManagerRepository
            .canRequestPackageInstalls(),
      ),
    );
  }

  void _onInstallPermissionRequested(
    OnboardingInstallPermissionRequested event,
    Emitter<OnboardingState> emit,
  ) {
    _packageManagerRepository.openInstallUnknownAppsSettings();
    emit(
      state.copyWith(
        isAndroidPermissionsSupported: _packageManagerRepository.isSupported,
        canRequestPackageInstalls: _packageManagerRepository
            .canRequestPackageInstalls(),
      ),
    );
  }

  List<Uri> _buildShuffledGridUris(List<Uri> sourceUris) {
    if (sourceUris.isEmpty) return const [];
    final result = <Uri>[];
    while (result.length < _gridTileCount) {
      final batch = List<Uri>.of(sourceUris)..shuffle(_random);
      // Avoid immediate seam duplicate when cycling small catalogs.
      if (result.isNotEmpty && batch.length > 1 && batch.first == result.last) {
        final swap = batch.removeAt(0);
        batch.add(swap);
      }
      result.addAll(batch);
    }
    return List.unmodifiable(result.sublist(0, _gridTileCount));
  }
}
