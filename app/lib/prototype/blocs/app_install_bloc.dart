import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_install_bloc.freezed.dart';
part 'app_install_event.dart';
part 'app_install_state.dart';

/// Coordinates application downloads, installations, uninstallations, and
/// launches across all screens.
///
/// Resolves real build metadata from [BuildRepository] when needed, while
/// delegating download/install execution to [PackageInstallRepository] (mocked
/// until `background_downloader` and `ackpine_android` are wired in).
class AppInstallBloc extends Bloc<AppInstallEvent, AppInstallState> {
  new({required this._packageInstallRepository, required this._buildRepository})
    : super(
        AppInstallState(statuses: _packageInstallRepository.currentStatuses),
      ) {
    on<AppInstallSubscriptionRequested>(_onSubscriptionRequested);
    on<AppInstallPackagesSynced>(_onPackagesSynced);
    on<AppInstallDownloadRequested>(_onDownloadRequested);
    on<AppInstallDownloadCancelled>(_onDownloadCancelled);
    on<AppInstallInstallRequested>(_onInstallRequested);
    on<AppInstallUninstallRequested>(_onUninstallRequested);
    on<AppInstallOpenRequested>(_onOpenRequested);
    on<AppInstallNoticeDismissed>(_onNoticeDismissed);
  }

  final PackageInstallRepository _packageInstallRepository;
  final BuildRepository _buildRepository;

  final Map<String, AppBuild> _resolvedBuilds = {};
  final Map<String, AppInstallStatus> _localOverrides = {};

  Future<void> _onSubscriptionRequested(
    AppInstallSubscriptionRequested event,
    Emitter<AppInstallState> emit,
  ) => emit.forEach<Map<String, AppInstallStatus>>(
    _packageInstallRepository.watchStatuses(),
    onData: (repositoryStatuses) {
      repositoryStatuses.keys.forEach(_localOverrides.remove);
      return state.copyWith(statuses: _mergeStatuses(repositoryStatuses));
    },
  );

  Future<void> _onPackagesSynced(
    AppInstallPackagesSynced event,
    Emitter<AppInstallState> emit,
  ) => _packageInstallRepository.syncInstalledPackages(event.packageNames);

  Future<void> _onDownloadRequested(
    AppInstallDownloadRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    final packageName = event.app.packageName;
    _clearOverride(packageName, emit);

    final build = await _resolveBuild(
      app: event.app,
      providedBuild: event.build,
      preferredArchitectures: event.preferredArchitectures,
      emit: emit,
    );
    if (build == null) return;

    await _packageInstallRepository.startDownload(app: event.app, build: build);
  }

  Future<void> _onDownloadCancelled(
    AppInstallDownloadCancelled event,
    Emitter<AppInstallState> emit,
  ) async {
    _clearOverride(event.packageName, emit);
    await _packageInstallRepository.cancelDownload(
      packageName: event.packageName,
    );
  }

  Future<void> _onInstallRequested(
    AppInstallInstallRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    final packageName = event.app.packageName;
    _clearOverride(packageName, emit);

    final build = await _resolveBuild(
      app: event.app,
      providedBuild: event.build,
      preferredArchitectures: event.preferredArchitectures,
      emit: emit,
    );
    if (build == null) return;

    await _packageInstallRepository.install(app: event.app, build: build);
  }

  Future<void> _onUninstallRequested(
    AppInstallUninstallRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    _clearOverride(event.packageName, emit);
    await _packageInstallRepository.uninstall(packageName: event.packageName);
  }

  Future<void> _onOpenRequested(
    AppInstallOpenRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    final opened = await _packageInstallRepository.openApp(
      packageName: event.packageName,
    );
    emit(
      state.copyWith(
        notice: opened
            ? .appOpened(packageName: event.packageName)
            : .appOpenFailed(packageName: event.packageName),
      ),
    );
  }

  void _onNoticeDismissed(
    AppInstallNoticeDismissed event,
    Emitter<AppInstallState> emit,
  ) {
    if (state.notice == null) return;
    emit(state.copyWith(notice: null));
  }

  Future<AppBuild?> _resolveBuild({
    required AppInfo app,
    required AppBuild? providedBuild,
    required List<String> preferredArchitectures,
    required Emitter<AppInstallState> emit,
  }) async {
    final packageName = app.packageName;
    final cached = providedBuild ?? _resolvedBuilds[packageName];
    if (cached != null) {
      _resolvedBuilds[packageName] = cached;
      return cached;
    }

    try {
      final resolved = await _buildRepository.getLatestBuildForApp(
        app.id,
        preferredArchitectures: preferredArchitectures,
      );
      if (resolved == null) {
        _setOverride(
          packageName,
          .failed(message: "No compatible build available for ${app.name}."),
          emit,
        );
        return null;
      }
      _resolvedBuilds[packageName] = resolved;
      return resolved;
    } on VendingException catch (error) {
      _setOverride(packageName, .failed(message: error.message), emit);
      return null;
    }
  }

  void _clearOverride(String packageName, Emitter<AppInstallState> emit) {
    if (_localOverrides.remove(packageName) != null) {
      emit(
        state.copyWith(
          statuses: _mergeStatuses(_packageInstallRepository.currentStatuses),
        ),
      );
    }
  }

  void _setOverride(
    String packageName,
    AppInstallStatus status,
    Emitter<AppInstallState> emit,
  ) {
    _localOverrides[packageName] = status;
    emit(
      state.copyWith(
        statuses: _mergeStatuses(_packageInstallRepository.currentStatuses),
      ),
    );
  }

  Map<String, AppInstallStatus> _mergeStatuses(
    Map<String, AppInstallStatus> repositoryStatuses,
  ) => {...repositoryStatuses, ..._localOverrides};
}
