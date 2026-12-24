import 'package:app/data/models/models.dart';
import 'package:app/data/repositories/repositories.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toast/toast.dart';

/// Bridges [AppInstallBloc]'s download/install steps into a unified
/// Play-Store-style install/update flow (auto-chaining `AppDownloaded` into
/// `AppInstallInstallRequested` and dispatching user-visible toasts for
/// [AppInstallNotice]).
class BackendInstallCoordinatorController extends ChangeNotifier {
  new({required this._installBloc, this._packageManagerRepository});

  final AppInstallBloc _installBloc;
  final PackageManagerRepository? _packageManagerRepository;

  List<String> get _preferredArchitectures {
    final abis = _packageManagerRepository?.supportedArchitectures ?? const [];
    return abis.isNotEmpty ? abis : preferredDeviceArchitectures;
  }

  final Map<String, ({AppInfo app, AppBuild? build})> _pendingAutoInstall = {};
  final Map<String, AppInstalled> _previousInstalled = {};
  final Map<String, AppBuild> _knownBuilds = {};
  final Map<String, String> _appNames = {};
  final Set<String> _resolvingPackages = {};

  bool isResolving(String packageName) =>
      _resolvingPackages.contains(packageName);

  AppBuild? knownBuildOf(String packageName) => _knownBuilds[packageName];

  AppInstalled? previousInstalledOf(String packageName) =>
      _previousInstalled[packageName];

  void install(AppInfo app, {AppBuild? build}) {
    final packageName = app.packageName;
    final current = _installBloc.state.statusOf(packageName);
    if (current.isBusy || _resolvingPackages.contains(packageName)) return;

    _appNames[packageName] = app.name;
    if (build != null) {
      _knownBuilds[packageName] = build;
    }
    if (current is AppInstalled) {
      _previousInstalled[packageName] = current;
    }
    _pendingAutoInstall[packageName] = (app: app, build: build);

    if (build == null) {
      _resolvingPackages.add(packageName);
      notifyListeners();
    }

    _installBloc.add(
      AppInstallDownloadRequested(
        app: app,
        build: build,
        preferredArchitectures: _preferredArchitectures,
      ),
    );
  }

  void cancel(String packageName) {
    final changed = _resolvingPackages.remove(packageName);
    _pendingAutoInstall.remove(packageName);
    _previousInstalled.remove(packageName);
    if (changed) notifyListeners();
    _installBloc.add(AppInstallDownloadCancelled(packageName: packageName));
  }

  void uninstall(String packageName) {
    final changed = _resolvingPackages.remove(packageName);
    _pendingAutoInstall.remove(packageName);
    _previousInstalled.remove(packageName);
    if (changed) notifyListeners();
    _installBloc.add(AppInstallUninstallRequested(packageName: packageName));
  }

  void open(AppInfo app) {
    _appNames[app.packageName] = app.name;
    _installBloc.add(AppInstallOpenRequested(packageName: app.packageName));
  }

  void dismissError(String packageName) {
    final changed = _resolvingPackages.remove(packageName);
    _pendingAutoInstall.remove(packageName);
    _previousInstalled.remove(packageName);
    if (changed) notifyListeners();
    _installBloc.add(AppInstallDownloadCancelled(packageName: packageName));
  }

  void handleBlocState(AppInstallState state) {
    var resolvingChanged = false;
    for (final packageName in _resolvingPackages.toList()) {
      final status = state.statusOf(packageName);
      if (status is AppDownloading ||
          status is AppDownloaded ||
          status is AppInstalling ||
          status is AppInstallFailed) {
        _resolvingPackages.remove(packageName);
        resolvingChanged = true;
      }
    }
    if (resolvingChanged) {
      notifyListeners();
    }

    for (final entry in state.statuses.entries) {
      final packageName = entry.key;
      final status = entry.value;
      switch (status) {
        case AppDownloaded():
          final pending = _pendingAutoInstall.remove(packageName);
          if (pending != null) {
            _installBloc.add(
              AppInstallInstallRequested(
                app: pending.app,
                build: pending.build,
                preferredArchitectures: _preferredArchitectures,
              ),
            );
          }
        case AppInstalled():
          _pendingAutoInstall.remove(packageName);
          _previousInstalled.remove(packageName);
        case AppNotInstalled():
          if (!_resolvingPackages.contains(packageName)) {
            _pendingAutoInstall.remove(packageName);
            _previousInstalled.remove(packageName);
          }
        case AppInstallFailed():
          _pendingAutoInstall.remove(packageName);
        case AppDownloading() || AppInstalling() || AppUninstalling():
          break;
      }
    }

    if (state.notice case final notice?) {
      switch (notice) {
        case AppInstallOpened(:final packageName):
          final label = _appNames[packageName] ?? packageName;
          Toast.show("Opening $label...", cancelCurrent: true);
        case AppInstallOpenFailed(:final packageName):
          final label = _appNames[packageName] ?? packageName;
          Toast.show("Unable to open $label.", cancelCurrent: true);
      }
      _installBloc.add(const AppInstallNoticeDismissed());
    }
  }
}

class const BackendInstallCoordinatorScope({
  super.key,
  required super.notifier,
  required super.child,
}) extends InheritedNotifier<BackendInstallCoordinatorController> {
  static BackendInstallCoordinatorController of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<BackendInstallCoordinatorScope>()!
      .notifier!;
}

class const BackendInstallCoordinator({super.key, required final Widget child})
    extends StatefulWidget {
  @override
  State<BackendInstallCoordinator> createState() =>
      _BackendInstallCoordinatorState();
}

class _BackendInstallCoordinatorState extends State<BackendInstallCoordinator> {
  late final BackendInstallCoordinatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BackendInstallCoordinatorController(
      installBloc: context.read<AppInstallBloc>(),
      packageManagerRepository: context.read<PackageManagerRepository>(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<AppInstallBloc, AppInstallState>(
        listener: (_, state) => _controller.handleBlocState(state),
        child: BackendInstallCoordinatorScope(
          notifier: _controller,
          child: widget.child,
        ),
      );
}
