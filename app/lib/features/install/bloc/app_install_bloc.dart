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
         _initialState(
           _packageInstallRepository.currentStatuses,
           _packageManagerRepository,
         ),
       ) {
    _previousInstalled.addAll(state.previousInstalled);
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
    on<AppInstallForegroundChanged>(_onForegroundChanged);
  }

  final PackageInstallRepository _packageInstallRepository;
  final BuildRepository _buildRepository;
  final PackageManagerRepository? _packageManagerRepository;

  final Map<String, AppBuild> _resolvedBuilds = {};
  final Map<String, AppInstallStatus> _localOverrides = {};
  final Map<String, ({AppInfo app, AppBuild build})> _autoInstallTargets = {};
  final Map<String, AppInstalled> _previousInstalled = {};
  final Map<String, int> _downloadRequestGenerations = {};
  final Set<String> _startingDownloads = {};
  bool _isAppForeground = true;

  Future<void> _onSubscriptionRequested(
    AppInstallSubscriptionRequested event,
    Emitter<AppInstallState> emit,
  ) => emit.forEach<Map<String, AppInstallStatus>>(
    _packageInstallRepository.watchStatuses(),
    onData: (repositoryStatuses) {
      repositoryStatuses.keys.forEach(_localOverrides.remove);

      for (final entry in repositoryStatuses.entries) {
        final packageName = entry.key;
        switch (entry.value) {
          case AppDownloaded():
            _seedPreviousInstalledIfNeeded(packageName);
          case AppInstalled() || AppNotInstalled():
            _autoInstallTargets.remove(packageName);
            _previousInstalled.remove(packageName);
          case AppInstallFailed():
            _autoInstallTargets.remove(packageName);
          case AppDownloading():
            _seedPreviousInstalledIfNeeded(packageName);
          case AppInstalling() || AppUninstalling():
            break;
        }
      }

      _previousInstalled.removeWhere(
        (packageName, _) =>
            !repositoryStatuses.containsKey(packageName) &&
            !_startingDownloads.contains(packageName) &&
            !_localOverrides.containsKey(packageName),
      );
      _autoInstallTargets.removeWhere(
        (packageName, _) =>
            !repositoryStatuses.containsKey(packageName) &&
            !_startingDownloads.contains(packageName),
      );

      if (_isAppForeground) {
        _dispatchNextPendingAutoInstall(repositoryStatuses);
      }

      return state.copyWith(
        statuses: _mergeStatuses(repositoryStatuses),
        previousInstalled: Map.unmodifiable(_previousInstalled),
      );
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
    if (event.autoInstall &&
        (state.statusOf(packageName).isBusy ||
            _startingDownloads.contains(packageName))) {
      return;
    }

    if (state.statusOf(packageName) case final AppInstalled installed) {
      _previousInstalled[packageName] = installed;
    }

    final requestGeneration = _nextDownloadRequestGeneration(packageName);
    _startingDownloads.add(packageName);
    _clearOverride(packageName, emit);

    try {
      final build = await _resolveBuild(
        app: event.app,
        providedBuild: event.build,
        preferredArchitectures: _effectiveArchitectures(
          event.preferredArchitectures,
        ),
        reuseCachedBuild: false,
        emit: emit,
      );
      if (build == null ||
          emit.isDone ||
          _downloadRequestGenerations[packageName] != requestGeneration) {
        _autoInstallTargets.remove(packageName);
        return;
      }

      if (event.autoInstall) {
        _autoInstallTargets[packageName] = (app: event.app, build: build);
      } else {
        _autoInstallTargets.remove(packageName);
      }

      await _packageInstallRepository.startDownload(
        app: event.app,
        build: build,
      );
    } finally {
      _startingDownloads.remove(packageName);
    }
  }

  Future<void> _onDownloadCancelled(
    AppInstallDownloadCancelled event,
    Emitter<AppInstallState> emit,
  ) async {
    final packageName = event.packageName;
    _nextDownloadRequestGeneration(packageName);
    _autoInstallTargets.remove(packageName);
    final previousChanged = _previousInstalled.remove(packageName) != null;
    _clearOverride(packageName, emit, forceEmit: previousChanged);
    await _packageInstallRepository.cancelDownload(packageName: packageName);
  }

  Future<void> _onInstallRequested(
    AppInstallInstallRequested event,
    Emitter<AppInstallState> emit,
  ) async {
    final packageName = event.app.packageName;
    _autoInstallTargets.remove(packageName);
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
    final packageName = event.packageName;
    _nextDownloadRequestGeneration(packageName);
    _autoInstallTargets.remove(packageName);
    final previousChanged = _previousInstalled.remove(packageName) != null;
    _clearOverride(packageName, emit, forceEmit: previousChanged);
    _resolvedBuilds.remove(packageName);
    await _packageInstallRepository.uninstall(packageName: packageName);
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
            ? .appOpened(packageName: event.packageName, appName: event.appName)
            : .appOpenFailed(
                packageName: event.packageName,
                appName: event.appName,
              ),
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

  void _onForegroundChanged(
    AppInstallForegroundChanged event,
    Emitter<AppInstallState> emit,
  ) {
    final wasForeground = _isAppForeground;
    _isAppForeground = event.isForeground;
    if (!wasForeground && _isAppForeground) {
      _dispatchNextPendingAutoInstall(_packageInstallRepository.currentStatuses);
    }
  }

  void _dispatchNextPendingAutoInstall(
    Map<String, AppInstallStatus> repositoryStatuses,
  ) {
    if (_autoInstallTargets.isEmpty) return;
    final hasActiveSession = repositoryStatuses.values.any(
      (status) => status is AppInstalling || status is AppUninstalling,
    );
    if (hasActiveSession) return;

    for (final entry in _autoInstallTargets.entries) {
      final packageName = entry.key;
      final target = entry.value;
      if (repositoryStatuses[packageName] case AppDownloaded(:final buildId)
          when buildId == target.build.id) {
        _autoInstallTargets.remove(packageName);
        add(AppInstallInstallRequested(app: target.app, build: target.build));
        return;
      }
    }
  }

  int _nextDownloadRequestGeneration(String packageName) {
    final next = (_downloadRequestGenerations[packageName] ?? 0) + 1;
    _downloadRequestGenerations[packageName] = next;
    return next;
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
          .failed(message: "Нет совместимой сборки для ${app.name}."),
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

  void _clearOverride(
    String packageName,
    Emitter<AppInstallState> emit, {
    bool forceEmit = false,
  }) {
    final removed = _localOverrides.remove(packageName) != null;
    if ((removed || forceEmit) && !emit.isDone) {
      emit(
        state.copyWith(
          statuses: _mergeStatuses(_packageInstallRepository.currentStatuses),
          previousInstalled: Map.unmodifiable(_previousInstalled),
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
          previousInstalled: Map.unmodifiable(_previousInstalled),
        ),
      );
    }
  }

  static AppInstallState _initialState(
    Map<String, AppInstallStatus> initialStatuses,
    PackageManagerRepository? packageManagerRepository,
  ) {
    final previousInstalled = <String, AppInstalled>{};
    if (packageManagerRepository != null &&
        packageManagerRepository.isSupported) {
      for (final entry in initialStatuses.entries) {
        switch (entry.value) {
          case AppDownloading() || AppDownloaded() || AppInstallFailed():
            final info = packageManagerRepository.getPackageInfo(entry.key);
            if (info != null) {
              previousInstalled[entry.key] = AppInstalled(
                installedVersionName: info.versionName,
                installedVersionCode: info.effectiveVersionCode,
              );
            }
          case AppNotInstalled() ||
              AppInstalling() ||
              AppInstalled() ||
              AppUninstalling():
            break;
        }
      }
    }
    return AppInstallState(
      statuses: initialStatuses,
      previousInstalled: Map.unmodifiable(previousInstalled),
    );
  }

  void _seedPreviousInstalledIfNeeded(String packageName) {
    if (_previousInstalled.containsKey(packageName)) return;
    final pm = _packageManagerRepository;
    if (pm == null || !pm.isSupported) return;
    final info = pm.getPackageInfo(packageName);
    if (info == null) return;
    _previousInstalled[packageName] = AppInstalled(
      installedVersionName: info.versionName,
      installedVersionCode: info.effectiveVersionCode,
    );
  }

  Map<String, AppInstallStatus> _mergeStatuses(
    Map<String, AppInstallStatus> repositoryStatuses,
  ) => {...repositoryStatuses, ..._localOverrides};
}
