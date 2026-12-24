import 'package:app/data/api/vending_exception.dart';
import 'package:app/data/models/models.dart';
import 'package:app/data/repositories/repositories.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_install_bloc.freezed.dart';
part 'app_install_event.dart';
part 'app_install_state.dart';

/// Coordinates application APK downloads, Android `PackageInstaller`
/// installations and uninstallations, installed-package synchronization, and
/// app launches across all screens.
///
/// Resolves real build metadata from [BuildRepository] (defaulting to the
/// device's real `Build.SUPPORTED_ABIS` from [PackageManagerRepository] when
/// available) and delegates native execution to [PackageInstallRepository].
class AppInstallBloc extends Bloc<AppInstallEvent, AppInstallState> {
  new({
    required this._packageInstallRepository,
    required this._buildRepository,
    this._packageManagerRepository,
  }) : super(
         AppInstallState(statuses: _packageInstallRepository.currentStatuses),
       ) {
    on<AppInstallSubscriptionRequested>(_onSubscriptionRequested);
    on<AppInstallPackagesSynced>(_onPackagesSynced, transformer: concurrent());
    on<AppInstallDownloadRequested>(
      _onDownloadRequested,
      transformer: concurrent(),
    );
    on<AppInstallDownloadCancelled>(
      _onDownloadCancelled,
      transformer: concurrent(),
    );
    on<AppInstallInstallRequested>(
      _onInstallRequested,
      transformer: concurrent(),
    );
    on<AppInstallUninstallRequested>(
      _onUninstallRequested,
      transformer: concurrent(),
    );
    on<AppInstallOpenRequested>(_onOpenRequested, transformer: concurrent());
    on<AppInstallNoticeDismissed>(_onNoticeDismissed);
  }

  final PackageInstallRepository _packageInstallRepository;
  final BuildRepository _buildRepository;
  final PackageManagerRepository? _packageManagerRepository;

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
      preferredArchitectures: _effectiveArchitectures(
        event.preferredArchitectures,
      ),
      reuseCachedBuild: false,
      emit: emit,
    );
    if (build == null || emit.isDone) return;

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
      preferredArchitectures: _effectiveArchitectures(
        event.preferredArchitectures,
      ),
      reuseCachedBuild: true,
      emit: emit,
    );
    if (build == null || emit.isDone) return;

    await _packageInstallRepository.install(app: event.app, build: build);
  }

  Future<void> _onUninstallRequested(
    AppInstallUninstallRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    _clearOverride(event.packageName, emit);
    _resolvedBuilds.remove(event.packageName);
    await _packageInstallRepository.uninstall(packageName: event.packageName);
  }

  Future<void> _onOpenRequested(
    AppInstallOpenRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    final opened = await _packageInstallRepository.openApp(
      packageName: event.packageName,
    );
    if (emit.isDone) return;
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

  List<String> _effectiveArchitectures(List<String> requested) {
    if (requested.isNotEmpty) return requested;
    return _packageManagerRepository?.supportedArchitectures ?? const [];
  }

  Future<AppBuild?> _resolveBuild({
    required AppInfo app,
    required AppBuild? providedBuild,
    required List<String> preferredArchitectures,
    required bool reuseCachedBuild,
    required Emitter<AppInstallState> emit,
  }) async {
    final packageName = app.packageName;
    if (providedBuild != null) {
      _resolvedBuilds[packageName] = providedBuild;
      return providedBuild;
    }
    if (reuseCachedBuild) {
      final cached = _resolvedBuilds[packageName];
      if (cached != null) return cached;
    }

    try {
      final resolved = await _buildRepository.getLatestBuildForApp(
        app.id,
        preferredArchitectures: preferredArchitectures,
      );
      if (emit.isDone) return null;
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
      if (!emit.isDone) {
        _setOverride(packageName, .failed(message: error.message), emit);
      }
      return null;
    }
  }

  void _clearOverride(String packageName, Emitter<AppInstallState> emit) {
    if (_localOverrides.remove(packageName) != null && !emit.isDone) {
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
    if (!emit.isDone) {
      emit(
        state.copyWith(
          statuses: _mergeStatuses(_packageInstallRepository.currentStatuses),
        ),
      );
    }
  }

  Map<String, AppInstallStatus> _mergeStatuses(
    Map<String, AppInstallStatus> repositoryStatuses,
  ) => {...repositoryStatuses, ..._localOverrides};
}
