import 'dart:async';
import 'dart:math' as math;

import 'package:app/app.dart' show AppTheme;
import 'package:app/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/models/models.dart';
import 'package:app/repositories/repositories.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motor/motor.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

void main() => runApp(const PrototypeApp());

// ---------------------------------------------------------------------------
// Composition root, runtime data-source switch & Backend DI scope
// ---------------------------------------------------------------------------

enum PrototypeDataSource { poc, backend }

const _defaultDataSource = bool.fromEnvironment("USE_BACKEND")
    ? PrototypeDataSource.backend
    : PrototypeDataSource.poc;

Uri? _tryParseBackendBaseUri(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      !uri.hasScheme ||
      (uri.scheme != "http" && uri.scheme != "https") ||
      uri.host.isEmpty) {
    return null;
  }
  return uri;
}

Uri _resolveDefaultBackendBaseUri() {
  const configured = String.fromEnvironment("API_BASE_URL");
  if (_tryParseBackendBaseUri(configured) case final uri?) {
    return uri;
  }
  if (!kIsWeb && defaultTargetPlatform == .android) {
    return Uri.parse("http://10.0.2.2:8000");
  }
  return Uri.parse("http://127.0.0.1:8000");
}

String _formatDisplayUri(Uri uri) {
  final text = uri.toString();
  return text.endsWith("/") && uri.path == "/"
      ? text.substring(0, text.length - 1)
      : text;
}

class _PrototypeConfigController extends ChangeNotifier {
  new({PrototypeDataSource? initialDataSource, Uri? initialBackendBaseUri})
    : _dataSource = initialDataSource ?? _defaultDataSource,
      _backendBaseUri =
          initialBackendBaseUri ?? _resolveDefaultBackendBaseUri();

  PrototypeDataSource _dataSource;
  Uri _backendBaseUri;
  bool _enteredStore = false;

  PrototypeDataSource get dataSource => _dataSource;
  Uri get backendBaseUri => _backendBaseUri;
  bool get enteredStore => _enteredStore;
  bool get isBackend => _dataSource == .backend;

  void setDataSource(PrototypeDataSource next) {
    if (_dataSource == next) return;
    _dataSource = next;
    notifyListeners();
  }

  void toggleDataSource() => setDataSource(isBackend ? .poc : .backend);

  void setBackendBaseUri(Uri next) {
    if (_backendBaseUri == next) return;
    _backendBaseUri = next;
    notifyListeners();
  }

  void markEnteredStore() {
    _enteredStore = true;
  }
}

class _PrototypeConfigScope
    extends InheritedNotifier<_PrototypeConfigController> {
  const new({required super.notifier, required super.child});

  static _PrototypeConfigController of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_PrototypeConfigScope>()!
      .notifier!;

  static _PrototypeConfigController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_PrototypeConfigScope>()!.notifier!;
}

class _BackendDependencyScope extends StatefulWidget {
  const new({super.key, required this.baseUri, required this.child});

  final Uri baseUri;
  final Widget child;

  @override
  State<_BackendDependencyScope> createState() =>
      _BackendDependencyScopeState();
}

class _BackendDependencyScopeState extends State<_BackendDependencyScope> {
  late final VendingApiClient _apiClient;
  late final AppRepository _appRepository;
  late final CategoryRepository _categoryRepository;
  late final BuildRepository _buildRepository;
  late final MockPackageInstallRepository _packageInstallRepository;

  @override
  void initState() {
    super.initState();
    _apiClient = VendingApiClient(baseUri: widget.baseUri);
    _appRepository = AppRepository(apiClient: _apiClient);
    _categoryRepository = CategoryRepository(apiClient: _apiClient);
    _buildRepository = BuildRepository(apiClient: _apiClient);
    _packageInstallRepository = MockPackageInstallRepository();
  }

  @override
  void dispose() {
    _apiClient.close();
    unawaited(_packageInstallRepository.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppRepository>.value(value: _appRepository),
      RepositoryProvider<CategoryRepository>.value(value: _categoryRepository),
      RepositoryProvider<BuildRepository>.value(value: _buildRepository),
      RepositoryProvider<PackageInstallRepository>.value(
        value: _packageInstallRepository,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ServerHealthCubit>(
          create: (context) {
            final cubit = ServerHealthCubit(
              appRepository: context.read<AppRepository>(),
            );
            unawaited(cubit.checkHealth());
            return cubit;
          },
        ),
        BlocProvider<CategoriesCubit>(
          create: (context) {
            final cubit = CategoriesCubit(
              categoryRepository: context.read<CategoryRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<AppInstallBloc>(
          create: (context) => AppInstallBloc(
            packageInstallRepository: context.read<PackageInstallRepository>(),
            buildRepository: context.read<BuildRepository>(),
          )..add(const AppInstallSubscriptionRequested()),
        ),
      ],
      child: _BackendInstallCoordinator(child: widget.child),
    ),
  );
}

/// Bridges [AppInstallBloc]'s download/install steps into a unified
/// Play-Store-style install/update flow (auto-chaining `AppDownloaded` into
/// `AppInstallInstallRequested` and dispatching user-visible toasts for
/// [AppInstallNotice]).
class _BackendInstallCoordinatorController extends ChangeNotifier {
  new({required this._installBloc});

  final AppInstallBloc _installBloc;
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
        preferredArchitectures: _preferredDeviceArchitectures,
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
                preferredArchitectures: _preferredDeviceArchitectures,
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

class _BackendInstallCoordinatorScope
    extends InheritedNotifier<_BackendInstallCoordinatorController> {
  const new({required super.notifier, required super.child});

  static _BackendInstallCoordinatorController of(
    BuildContext context,
  ) => context
      .dependOnInheritedWidgetOfExactType<_BackendInstallCoordinatorScope>()!
      .notifier!;
}

class _BackendInstallCoordinator extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_BackendInstallCoordinator> createState() =>
      _BackendInstallCoordinatorState();
}

class _BackendInstallCoordinatorState
    extends State<_BackendInstallCoordinator> {
  late final _BackendInstallCoordinatorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _BackendInstallCoordinatorController(
      installBloc: context.read<AppInstallBloc>(),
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
        child: _BackendInstallCoordinatorScope(
          notifier: _controller,
          child: widget.child,
        ),
      );
}

class PrototypeApp extends StatefulWidget {
  const new({super.key});

  @override
  State<PrototypeApp> createState() => _PrototypeAppState();
}

class _PrototypeAppState extends State<PrototypeApp> {
  final _config = _PrototypeConfigController();
  final _installStore = _InstallStore();

  @override
  void dispose() {
    _config.dispose();
    _installStore.dispose();
    super.dispose();
  }

  Widget _buildNavigatorWrapper(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return DefaultLocalizedTextStyle(
      style: typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
      child: TouchGroup(child: child),
    );
  }

  Widget _buildApp(BuildContext context) => ListenableBuilder(
    listenable: _config,
    builder: (context, _) {
      final Widget app = RawMaterialApp(
        key: ValueKey((_config.dataSource, _config.backendBaseUri)),

        // Debugging
        debugShowCheckedModeBanner: false,
        scrollBehavior: kDebugMode
            ? const MaterialScrollBehavior().copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
              )
            : null,

        // Localization
        title: "ITMO.Market",

        // Navigation
        builder: _buildNavigatorWrapper,
        home: _config.enteredStore
            ? const StoreScreen()
            : const OnboardingScreen(),
      );

      final Widget scopedApp = switch (_config.dataSource) {
        .poc => _InstallStoreScope(notifier: _installStore, child: app),
        .backend => _BackendDependencyScope(
          key: ValueKey(_config.backendBaseUri),
          baseUri: _config.backendBaseUri,
          child: app,
        ),
      };

      return _PrototypeConfigScope(notifier: _config, child: scopedApp);
    },
  );

  @override
  Widget build(BuildContext context) {
    final appBuilder = Builder(key: GlobalObjectKey(this), builder: _buildApp);
    return AppTheme(child: appBuilder);
  }
}

class const _DataSourceSegmentedSwitch({final bool compact = false})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = _PrototypeConfigScope.of(context);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    Widget buildSegment({
      required PrototypeDataSource value,
      required String label,
      required IconData icon,
    }) {
      final selected = config.dataSource == value;
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: LegacyThemeFactory.createButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            typescaleTheme: typescaleTheme,
            size: compact ? .extraSmall : .small,
            shape: .round,
            color: selected ? .filled : .text,
            containerColor: selected ? colorTheme.primary : Colors.transparent,
            contentColor: selected
                ? colorTheme.onPrimary
                : colorTheme.onSurfaceVariant,
            tapTargetSize: .shrinkWrap,
          ),
          onPressed: () => config.setDataSource(value),
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 6.0,
            children: [Icon(icon, size: 18.0, opticalSize: 20.0), Text(label)],
          ),
        ),
      );
    }

    return Surface(
      clipBehavior: .antiAlias,
      shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
      color: colorTheme.surfaceContainerHigh,
      child: Padding(
        padding: const .all(4.0),
        child: Flex.horizontal(
          mainAxisSize: .min,
          spacing: 4.0,
          children: [
            buildSegment(
              value: .poc,
              label: compact ? "PoC" : "PoC Data",
              icon: MaterialSymbols.science_rounded,
            ),
            buildSegment(
              value: .backend,
              label: compact ? "Backend" : "Real Backend",
              icon: MaterialSymbols.cloud_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class const _ServerUrlChip() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = _PrototypeConfigScope.of(context);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          size: .extraSmall,
          shape: .round,
          color: .tonal,
          containerColor: colorTheme.surfaceContainerHigh,
          contentColor: colorTheme.onSurfaceVariant,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: () => unawaited(_showServerUrlDialog(context)),
        child: Flex.horizontal(
          mainAxisSize: .min,
          spacing: 6.0,
          children: [
            const Icon(
              MaterialSymbols.dns_rounded,
              size: 16.0,
              opticalSize: 20.0,
            ),
            Flexible.loose(
              child: Text(
                config.backendBaseUri.authority,
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            const Icon(
              MaterialSymbols.edit_rounded,
              size: 14.0,
              opticalSize: 20.0,
            ),
          ],
        ),
      ),
    );
  }
}

class const _DataSourceBar() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = _PrototypeConfigScope.of(context);
    final padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: .fromLTRB(padding.left + 12.0, 6.0, padding.right + 12.0, 2.0),
      child: Flex.horizontal(
        spacing: 8.0,
        crossAxisAlignment: .center,
        children: [
          const _DataSourceSegmentedSwitch(compact: true),
          const Flexible.tight(child: SizedBox.shrink()),
          if (config.isBackend) const Flexible.loose(child: _ServerUrlChip()),
        ],
      ),
    );
  }
}

Future<void> _showServerUrlDialog(BuildContext context) async {
  final config = _PrototypeConfigScope.read(context);
  final nextUri = await showDialog<Uri>(
    context: context,
    builder: (dialogContext) =>
        _ServerUrlDialog(initialUri: config.backendBaseUri),
  );
  if (nextUri != null) {
    config.setBackendBaseUri(nextUri);
  }
}

class _ServerUrlDialog extends StatefulWidget {
  const new({required this.initialUri});

  final Uri initialUri;

  @override
  State<_ServerUrlDialog> createState() => _ServerUrlDialogState();
}

class _ServerUrlDialogState extends State<_ServerUrlDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _formatDisplayUri(widget.initialUri),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyPreset(String url) {
    _controller
      ..text = url
      ..selection = TextSelection.collapsed(offset: url.length);
    if (_errorText != null) {
      setState(() => _errorText = null);
    }
  }

  void _submit() {
    final parsed = _tryParseBackendBaseUri(_controller.text);
    if (parsed == null) {
      setState(
        () => _errorText = "Enter a valid http:// or https:// URL with a host.",
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const .symmetric(horizontal: 24.0, vertical: 24.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420.0),
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerExtraLarge),
          color: colorTheme.surfaceContainerHigh,
          child: Padding(
            padding: const .all(24.0),
            child: Flex.vertical(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              spacing: 16.0,
              children: [
                Text(
                  "Backend server URL",
                  style: typescaleTheme.headlineSmall.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                ),
                Text(
                  "Point the prototype to a running ITMO.Market FastAPI server.",
                  style: typescaleTheme.bodyMedium.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: .url,
                  textInputAction: .done,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: "Base URL",
                    hintText: "http://127.0.0.1:8000",
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    final current = value.text.trim();
                    return Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        _CategoryFilterChip(
                          label: "Emulator (10.0.2.2:8000)",
                          selected: current == "http://10.0.2.2:8000",
                          onPressed: () => _applyPreset("http://10.0.2.2:8000"),
                        ),
                        _CategoryFilterChip(
                          label: "Localhost (127.0.0.1:8000)",
                          selected: current == "http://127.0.0.1:8000",
                          onPressed: () =>
                              _applyPreset("http://127.0.0.1:8000"),
                        ),
                      ],
                    );
                  },
                ),
                Flex.horizontal(
                  mainAxisAlignment: .end,
                  spacing: 8.0,
                  children: [
                    SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: TextButton(
                        style: LegacyThemeFactory.createButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          typescaleTheme: typescaleTheme,
                          size: .small,
                          color: .text,
                          tapTargetSize: .shrinkWrap,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("Cancel"),
                      ),
                    ),
                    SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: FilledButton(
                        style: LegacyThemeFactory.createButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          typescaleTheme: typescaleTheme,
                          size: .small,
                          color: .filled,
                          tapTargetSize: .shrinkWrap,
                        ),
                        onPressed: _submit,
                        child: const Text("Save"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Presentation view models & pure mappers (Clean Architecture UI boundary)
// ---------------------------------------------------------------------------

class const _CategoryViewData({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
}) {
  static _CategoryViewData fromPoc(PrototypeCategory category) =>
      _CategoryViewData(
        id: category.id,
        name: category.name,
        slug: category.slug,
        appsCount: category.appsCount,
      );

  static _CategoryViewData fromBackend(AppCategory category) =>
      _CategoryViewData(
        id: category.id,
        name: category.name,
        slug: category.slug,
        appsCount: category.appsCount,
      );
}

class const _AppBuildViewData({
  required final String id,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String fileName,
  required final int sizeInBytes,
  required final DateTime createdAt,
}) {
  static _AppBuildViewData fromPoc(PrototypeAppBuild build) =>
      _AppBuildViewData(
        id: build.id,
        versionName: build.versionName,
        versionCode: build.versionCode,
        architecture: build.architecture,
        fileName: build.fileName,
        sizeInBytes: build.sizeInBytes,
        createdAt: build.createdAt,
      );

  static _AppBuildViewData fromBackend(AppBuild build) => _AppBuildViewData(
    id: build.id,
    versionName: build.versionName,
    versionCode: build.versionCode,
    architecture: build.architecture,
    fileName: build.fileName,
    sizeInBytes: build.sizeInBytes,
    createdAt: build.createdAt,
  );
}

sealed class const _AppIconSpec();

final class const _PocAppIconSpec({
  required final bool hasIcon,
  required final Color color,
  required final IconData icon,
}) extends _AppIconSpec;

final class const _NetworkAppIconSpec({
  required final Uri uri,
  final bool hasIcon = true,
}) extends _AppIconSpec;

sealed class const PrototypeScreenshot({required final int index});

final class const PocPrototypeScreenshot({
  required super.index,
  required final String appName,
  required final Color color,
  required final IconData icon,
}) extends PrototypeScreenshot;

final class const NetworkPrototypeScreenshot({
  required super.index,
  required final Uri uri,
}) extends PrototypeScreenshot;

class const _AppViewData({
  required final String id,
  required final String name,
  required final String developer,
  required final String categoryName,
  required final String packageName,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  required final _AppIconSpec icon,
}) {
  String get ageRatingLabel => "$ageRating+";

  static _AppViewData fromPoc(PrototypeAppItem app) => _AppViewData(
    id: app.id,
    name: app.name,
    developer: app.developer,
    categoryName: _categoryById(app.categoryId).name,
    packageName: app.packageName,
    shortDescription: app.shortDescription,
    fullDescription: app.fullDescription,
    ageRating: app.ageRating,
    icon: _PocAppIconSpec(
      hasIcon: app.hasIcon,
      color: app.color,
      icon: app.icon,
    ),
  );

  static _AppViewData fromBackend(
    AppInfo app, {
    required String categoryName,
    required Uri iconUri,
    bool hasIcon = true,
  }) => _AppViewData(
    id: app.id,
    name: app.name,
    developer: app.developer,
    categoryName: categoryName,
    packageName: app.packageName,
    shortDescription: app.shortDescription,
    fullDescription: app.fullDescription,
    ageRating: app.ageRating,
    icon: _NetworkAppIconSpec(uri: iconUri, hasIcon: hasIcon),
  );
}

sealed class const _InstallViewState() {
  bool get isInProgress =>
      this is _InstallViewPending ||
      this is _InstallViewDownloading ||
      this is _InstallViewInstalling ||
      this is _InstallViewUninstalling;
}

final class const _InstallViewNotInstalled() extends _InstallViewState;

final class const _InstallViewPending({
  final int? totalBytes,
  final bool isUpdate = false,
}) extends _InstallViewState;

final class const _InstallViewDownloading({
  final double? progress,
  final int? totalBytes,
  final bool isUpdate = false,
}) extends _InstallViewState;

final class const _InstallViewInstalling({final bool isUpdate = false})
    extends _InstallViewState;

final class const _InstallViewInstalled({
  final String? versionName,
  final bool hasUpdate = false,
  final String? updateVersionName,
}) extends _InstallViewState;

final class const _InstallViewUninstalling() extends _InstallViewState;

final class const _InstallViewFailed({
  required final String message,
  final bool hasPreviousInstalled = false,
}) extends _InstallViewState;

class const _InstallActions({
  required final VoidCallback? onInstall,
  required final VoidCallback onCancel,
  required final VoidCallback onOpen,
  required final VoidCallback onUninstall,
  required final VoidCallback onDismissError,
}) {
  static const empty = _InstallActions(
    onInstall: null,
    onCancel: _noop,
    onOpen: _noop,
    onUninstall: _noop,
    onDismissError: _noop,
  );

  static void _noop() {}
}

_InstallViewState _mapPocInstallState(
  PrototypeAppItem app,
  _InstallStore store, {
  PrototypeAppBuild? targetBuild,
}) {
  final status = store.statusOf(app.packageName);
  final effectiveBuild = targetBuild ?? _recommendedBuildForApp(app.id);
  final hasUpdate = store.hasUpdateAvailable(app, build: effectiveBuild);
  return switch (status) {
    _InstallNotInstalled() => const _InstallViewNotInstalled(),
    _InstallPending(:final build, :final previousInstalled) =>
      _InstallViewPending(
        totalBytes: build.sizeInBytes,
        isUpdate: previousInstalled != null,
      ),
    _InstallDownloading(
      :final build,
      :final progress,
      :final previousInstalled,
    ) =>
      _InstallViewDownloading(
        progress: progress,
        totalBytes: build.sizeInBytes,
        isUpdate: previousInstalled != null,
      ),
    _InstallInstalling(:final previousInstalled) => _InstallViewInstalling(
      isUpdate: previousInstalled != null,
    ),
    _InstallInstalled(:final versionName) => _InstallViewInstalled(
      versionName: versionName,
      hasUpdate: hasUpdate,
      updateVersionName: hasUpdate ? effectiveBuild?.versionName : null,
    ),
    _InstallUninstalling() => const _InstallViewUninstalling(),
    _InstallFailed(:final message, :final previousInstalled) =>
      _InstallViewFailed(
        message: message,
        hasPreviousInstalled: previousInstalled != null,
      ),
  };
}

_InstallActions _mapPocInstallActions(
  PrototypeAppItem app,
  _InstallStore store, {
  PrototypeAppBuild? targetBuild,
}) {
  final effectiveBuild = targetBuild ?? _recommendedBuildForApp(app.id);
  return _InstallActions(
    onInstall: effectiveBuild != null
        ? () => store.install(app, build: effectiveBuild)
        : null,
    onCancel: () => store.cancel(app.packageName),
    onOpen: () => store.openApp(app),
    onUninstall: () => store.uninstall(app.packageName),
    onDismissError: () => store.dismissError(app.packageName),
  );
}

_InstallViewState _mapBackendInstallState(
  AppInfo app,
  AppInstallStatus status,
  _BackendInstallCoordinatorController coordinator, {
  AppBuild? targetBuild,
}) {
  final packageName = app.packageName;
  final effectiveBuild = targetBuild ?? coordinator.knownBuildOf(packageName);
  final previousInstalled = coordinator.previousInstalledOf(packageName);

  if (coordinator.isResolving(packageName) &&
      (status is AppNotInstalled || status is AppInstallFailed)) {
    return _InstallViewPending(
      totalBytes: effectiveBuild?.sizeInBytes,
      isUpdate: previousInstalled != null,
    );
  }

  return switch (status) {
    AppNotInstalled() => const _InstallViewNotInstalled(),
    AppDownloading(:final progress) => _InstallViewDownloading(
      progress: progress,
      totalBytes: effectiveBuild?.sizeInBytes,
      isUpdate: previousInstalled != null,
    ),
    AppDownloaded() || AppInstalling() => _InstallViewInstalling(
      isUpdate: previousInstalled != null,
    ),
    AppInstalled(:final installedVersionName, :final installedVersionCode) =>
      () {
        final hasUpdate =
            targetBuild != null &&
            installedVersionCode != null &&
            targetBuild.versionCode > installedVersionCode;
        return _InstallViewInstalled(
          versionName: installedVersionName,
          hasUpdate: hasUpdate,
          updateVersionName: hasUpdate ? targetBuild.versionName : null,
        );
      }(),
    AppUninstalling() => const _InstallViewUninstalling(),
    AppInstallFailed(:final message) => _InstallViewFailed(
      message: message,
      hasPreviousInstalled: previousInstalled != null,
    ),
  };
}

_InstallActions _mapBackendInstallActions(
  AppInfo app,
  _BackendInstallCoordinatorController coordinator, {
  AppBuild? targetBuild,
  bool allowInstallWithoutBuild = true,
}) => _InstallActions(
  onInstall: targetBuild != null || allowInstallWithoutBuild
      ? () => coordinator.install(app, build: targetBuild)
      : null,
  onCancel: () => coordinator.cancel(app.packageName),
  onOpen: () => coordinator.open(app),
  onUninstall: () => coordinator.uninstall(app.packageName),
  onDismissError: () => coordinator.dismissError(app.packageName),
);

List<_AppViewData> get _skeletonAppPlaceholders => [
  for (final app in _apps.take(6)) _AppViewData.fromPoc(app),
];

List<_CategoryViewData> get _skeletonCategoryPlaceholders => [
  for (final category in _categories) _CategoryViewData.fromPoc(category),
];

// ---------------------------------------------------------------------------
// Prototype data models (mirrors AppCategory, AppInfo, AppBuild) & static data
// ---------------------------------------------------------------------------

class const PrototypeCategory({
  required final String id,
  required final String name,
  required final String slug,
  required final int appsCount,
});

class const PrototypeAppBuild({
  required final String id,
  required final String appId,
  required final String versionName,
  required final int versionCode,
  required final String architecture,
  required final String fileName,
  required final int sizeInBytes,
  required final DateTime createdAt,
});

class const PrototypeAppItem({
  required final String id,
  required final String name,
  required final String developer,
  required final String categoryId,
  required final String packageName,
  required final String shortDescription,
  required final String fullDescription,
  required final int ageRating,
  final bool hasIcon = true,
  required final int screenshotCount,
  required final Color color,
  required final IconData icon,
}) {
  String get ageRatingLabel => "$ageRating+";
}

// Sorted alphabetically by name, matching CategoryRepository / server ordering.
const _categories = <PrototypeCategory>[
  PrototypeCategory(
    id: "cat-finance",
    name: "Finance",
    slug: "finance",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-games",
    name: "Games",
    slug: "games",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-government",
    name: "Government",
    slug: "government",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-tools",
    name: "Tools",
    slug: "tools",
    appsCount: 2,
  ),
  PrototypeCategory(
    id: "cat-transport",
    name: "Transport",
    slug: "transport",
    appsCount: 2,
  ),
];

const _apps = <PrototypeAppItem>[
  PrototypeAppItem(
    id: "app-payflow",
    name: "PayFlow",
    developer: "PayFlow LLC",
    categoryId: "cat-finance",
    packageName: "ru.payflow.app",
    shortDescription: "Instant transfers, cards, and spending insights.",
    fullDescription:
        "Manage everyday payments, virtual cards, and monthly budgets in one "
        "place. Track expenses by category, split bills with friends, and "
        "receive real-time notifications for every transaction.",
    ageRating: 6,
    screenshotCount: 4,
    color: Color(0xFF0F766E),
    icon: MaterialSymbols.credit_card_rounded,
  ),
  PrototypeAppItem(
    id: "app-coinvault",
    name: "CoinVault",
    developer: "Nordic FinTech",
    categoryId: "cat-finance",
    packageName: "com.nordicfintech.coinvault",
    shortDescription: "Savings goals and currency converter.",
    fullDescription:
        "Set automatic savings targets, monitor exchange rates, and plan "
        "recurring payments with a clean, distraction-free interface.",
    ageRating: 12,
    screenshotCount: 3,
    color: Color(0xFFB45309),
    icon: MaterialSymbols.savings_rounded,
  ),
  PrototypeAppItem(
    id: "app-itmo-campus",
    name: "ITMO.Campus",
    developer: "ITMO University",
    categoryId: "cat-tools",
    packageName: "ru.itmo.campus",
    shortDescription: "Schedule, campus map, and digital student ID.",
    fullDescription:
        "Everything needed for campus life: up-to-date class timetables, "
        "building navigation, exam grades, and quick digital pass access.",
    ageRating: 0,
    screenshotCount: 4,
    color: Color(0xFF1D4ED8),
    icon: MaterialSymbols.school_rounded,
  ),
  PrototypeAppItem(
    id: "app-quickscan",
    name: "QuickScan",
    developer: "ToolBox Studio",
    categoryId: "cat-tools",
    packageName: "studio.toolbox.quickscan",
    shortDescription: "Fast QR, barcode, and document scanner.",
    fullDescription:
        "Scan QR codes, Wi-Fi credentials, and paper documents directly to "
        "PDF. Works completely offline with automatic edge detection.",
    ageRating: 0,
    screenshotCount: 3,
    color: Color(0xFF4338CA),
    icon: MaterialSymbols.qr_code_scanner_rounded,
  ),
  PrototypeAppItem(
    id: "app-pixel-quest",
    name: "Pixel Quest",
    developer: "PixelForge Games",
    categoryId: "cat-games",
    packageName: "games.pixelforge.quest",
    shortDescription: "Turn-based dungeon crawler with procedural floors.",
    fullDescription:
        "Explore randomly generated dungeons, collect relics, and master "
        "tactical turn-based combat across dozens of hand-crafted biomes.",
    ageRating: 12,
    screenshotCount: 5,
    color: Color(0xFF7E22CE),
    icon: MaterialSymbols.castle_rounded,
  ),
  PrototypeAppItem(
    id: "app-block-2048",
    name: "Block 2048",
    developer: "SimplePlay",
    categoryId: "cat-games",
    packageName: "com.simpleplay.block2048",
    shortDescription: "Minimalist number puzzle with daily boards.",
    fullDescription:
        "Slide matching tiles to reach 2048 and beyond. Includes undo support, "
        "daily leaderboards, and multiple grid sizes.",
    ageRating: 0,
    hasIcon: false,
    screenshotCount: 3,
    color: Color(0xFFC2410C),
    icon: MaterialSymbols.grid_view_rounded,
  ),
  PrototypeAppItem(
    id: "app-civichub",
    name: "CivicHub",
    developer: "Digital Services Agency",
    categoryId: "cat-government",
    packageName: "gov.digital.civichub",
    shortDescription: "Digital documents, appointments, and public forms.",
    fullDescription:
        "Book municipal appointments, store verified digital certificates, and "
        "track application statuses securely from your phone.",
    ageRating: 6,
    screenshotCount: 4,
    color: Color(0xFF0066CC),
    icon: MaterialSymbols.verified_user_rounded,
  ),
  PrototypeAppItem(
    id: "app-taxbuddy",
    name: "TaxBuddy",
    developer: "Public Finance Lab",
    categoryId: "cat-government",
    packageName: "ru.publicfinancelab.taxbuddy",
    shortDescription: "Simple receipts and self-employed tax reminders.",
    fullDescription:
        "Issue digital receipts in seconds, view annual income summaries, and "
        "get timely reminders before filing deadlines.",
    ageRating: 16,
    screenshotCount: 0,
    color: Color(0xFF0369A1),
    icon: MaterialSymbols.receipt_long_rounded,
  ),
  PrototypeAppItem(
    id: "app-cityroute",
    name: "CityRoute",
    developer: "MetroMaps Inc.",
    categoryId: "cat-transport",
    packageName: "com.metromaps.cityroute",
    shortDescription: "Live transit arrivals, offline maps, and routing.",
    fullDescription:
        "Plan bus, metro, and walking trips with real-time arrival estimates. "
        "Download city maps for reliable offline navigation anywhere.",
    ageRating: 0,
    screenshotCount: 4,
    color: Color(0xFF15803D),
    icon: MaterialSymbols.map_rounded,
  ),
  PrototypeAppItem(
    id: "app-railpass",
    name: "RailPass",
    developer: "Transit Tickets Corp.",
    categoryId: "cat-transport",
    packageName: "com.transittickets.railpass",
    shortDescription: "Train timetables, seat maps, and mobile tickets.",
    fullDescription:
        "Search suburban and intercity rail routes, pick seats on interactive "
        "car diagrams, and keep boarding passes ready offline.",
    ageRating: 8,
    screenshotCount: 3,
    color: Color(0xFFB91C1C),
    icon: MaterialSymbols.train_rounded,
  ),
];

final _builds = <PrototypeAppBuild>[
  PrototypeAppBuild(
    id: "bld-payflow-arm64",
    appId: "app-payflow",
    versionName: "4.2.0",
    versionCode: 420,
    architecture: "arm64-v8a",
    fileName: "payflow-4.2.0-arm64-v8a.apk",
    sizeInBytes: 49356800,
    createdAt: DateTime.utc(2026, 12, 12, 10, 30),
  ),
  PrototypeAppBuild(
    id: "bld-payflow-armv7",
    appId: "app-payflow",
    versionName: "4.2.0",
    versionCode: 420,
    architecture: "armeabi-v7a",
    fileName: "payflow-4.2.0-armeabi-v7a.apk",
    sizeInBytes: 44105728,
    createdAt: DateTime.utc(2026, 12, 12, 10, 30),
  ),
  PrototypeAppBuild(
    id: "bld-coinvault-universal",
    appId: "app-coinvault",
    versionName: "2.8.1",
    versionCode: 281,
    architecture: "universal",
    fileName: "coinvault-2.8.1-universal.apk",
    sizeInBytes: 32256000,
    createdAt: DateTime.utc(2026, 11, 28, 16, 15),
  ),
  PrototypeAppBuild(
    id: "bld-itmo-campus-arm64",
    appId: "app-itmo-campus",
    versionName: "3.5.0",
    versionCode: 350,
    architecture: "arm64-v8a",
    fileName: "itmo-campus-3.5.0-arm64-v8a.apk",
    sizeInBytes: 27033600,
    createdAt: DateTime.utc(2026, 12, 18, 9, 0),
  ),
  PrototypeAppBuild(
    id: "bld-itmo-campus-universal",
    appId: "app-itmo-campus",
    versionName: "3.5.0",
    versionCode: 350,
    architecture: "universal",
    fileName: "itmo-campus-3.5.0-universal.apk",
    sizeInBytes: 35127296,
    createdAt: DateTime.utc(2026, 12, 18, 9, 0),
  ),
  PrototypeAppBuild(
    id: "bld-quickscan-arm64",
    appId: "app-quickscan",
    versionName: "1.9.4",
    versionCode: 194,
    architecture: "arm64-v8a",
    fileName: "quickscan-1.9.4-arm64-v8a.apk",
    sizeInBytes: 15155200,
    createdAt: DateTime.utc(2026, 12, 5, 14, 20),
  ),
  PrototypeAppBuild(
    id: "bld-pixel-quest-arm64",
    appId: "app-pixel-quest",
    versionName: "1.4.2",
    versionCode: 142,
    architecture: "arm64-v8a",
    fileName: "pixel-quest-1.4.2-arm64-v8a.apk",
    sizeInBytes: 91443200,
    createdAt: DateTime.utc(2026, 12, 15, 19, 45),
  ),
  PrototypeAppBuild(
    id: "bld-pixel-quest-x86_64",
    appId: "app-pixel-quest",
    versionName: "1.4.2",
    versionCode: 142,
    architecture: "x86_64",
    fileName: "pixel-quest-1.4.2-x86_64.apk",
    sizeInBytes: 94896128,
    createdAt: DateTime.utc(2026, 12, 15, 19, 45),
  ),
  PrototypeAppBuild(
    id: "bld-block-2048-universal",
    appId: "app-block-2048",
    versionName: "2.1.0",
    versionCode: 210,
    architecture: "universal",
    fileName: "block-2048-2.1.0-universal.apk",
    sizeInBytes: 12390400,
    createdAt: DateTime.utc(2026, 10, 22, 11, 10),
  ),
  PrototypeAppBuild(
    id: "bld-civichub-arm64",
    appId: "app-civichub",
    versionName: "6.0.3",
    versionCode: 603,
    architecture: "arm64-v8a",
    fileName: "civichub-6.0.3-arm64-v8a.apk",
    sizeInBytes: 56012800,
    createdAt: DateTime.utc(2026, 12, 19, 8, 15),
  ),
  PrototypeAppBuild(
    id: "bld-civichub-armv7",
    appId: "app-civichub",
    versionName: "6.0.3",
    versionCode: 603,
    architecture: "armeabi-v7a",
    fileName: "civichub-6.0.3-armeabi-v7a.apk",
    sizeInBytes: 51904512,
    createdAt: DateTime.utc(2026, 12, 19, 8, 15),
  ),
  PrototypeAppBuild(
    id: "bld-taxbuddy-universal",
    appId: "app-taxbuddy",
    versionName: "2.3.0",
    versionCode: 230,
    architecture: "universal",
    fileName: "taxbuddy-2.3.0-universal.apk",
    sizeInBytes: 23449600,
    createdAt: DateTime.utc(2026, 11, 14, 13, 0),
  ),
  PrototypeAppBuild(
    id: "bld-cityroute-arm64",
    appId: "app-cityroute",
    versionName: "5.1.2",
    versionCode: 512,
    architecture: "arm64-v8a",
    fileName: "cityroute-5.1.2-arm64-v8a.apk",
    sizeInBytes: 64921600,
    createdAt: DateTime.utc(2026, 12, 16, 17, 5),
  ),
  PrototypeAppBuild(
    id: "bld-railpass-arm64",
    appId: "app-railpass",
    versionName: "3.0.7",
    versionCode: 307,
    architecture: "arm64-v8a",
    fileName: "railpass-3.0.7-arm64-v8a.apk",
    sizeInBytes: 38502400,
    createdAt: DateTime.utc(2026, 12, 2, 12, 40),
  ),
];

const _preferredDeviceArchitectures = <String>["arm64-v8a", "armeabi-v7a"];
const _universalArchitectures = <String>{"universal", "noarch", "all"};

PrototypeCategory _categoryById(String id) => _categories.firstWhere(
  (category) => category.id == id,
  orElse: () => _categories.first,
);

PrototypeCategory _categoryBySlug(String slug) => _categories.firstWhere(
  (category) => category.slug == slug,
  orElse: () => _categories.first,
);

IconData _categoryIconForSlug(String slug) => switch (slug) {
  "finance" => MaterialSymbols.account_balance_wallet_rounded,
  "games" => MaterialSymbols.sports_esports_rounded,
  "government" => MaterialSymbols.account_balance_rounded,
  "tools" => MaterialSymbols.build_rounded,
  "transport" => MaterialSymbols.directions_transit_rounded,
  _ => MaterialSymbols.category_rounded,
};

List<PrototypeAppBuild> _latestBuildsForApp(String appId) =>
    _builds.where((build) => build.appId == appId).toList();

PrototypeAppBuild? _selectRecommendedBuild(List<PrototypeAppBuild> builds) {
  if (builds.isEmpty) return null;
  final byArch = <String, PrototypeAppBuild>{};
  for (final build in builds) {
    final key = build.architecture.toLowerCase();
    final existing = byArch[key];
    if (existing == null || build.versionCode > existing.versionCode) {
      byArch[key] = build;
    }
  }
  for (final arch in _preferredDeviceArchitectures) {
    if (byArch[arch] case final match?) return match;
  }
  for (final universal in _universalArchitectures) {
    if (byArch[universal] case final match?) return match;
  }
  return null;
}

PrototypeAppBuild? _recommendedBuildForApp(String appId) =>
    _selectRecommendedBuild(_latestBuildsForApp(appId));

// Strictly same-category apps only, matching AppDetailBloc._loadSimilarApps.
List<PrototypeAppItem> _similarAppsFor(PrototypeAppItem current) => _apps
    .where(
      (app) => app.id != current.id && app.categoryId == current.categoryId,
    )
    .take(5)
    .toList();

String _formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return "${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB";
  }
  if (bytes >= 1024) {
    return "${(bytes / 1024).toStringAsFixed(0)} KB";
  }
  return "$bytes B";
}

String _formatReleaseDate(DateTime date) {
  const months = <String>[
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  final utc = date.toUtc();
  return "${months[utc.month - 1]} ${utc.day}, ${utc.year}";
}

// ---------------------------------------------------------------------------
// Shared in-memory Play-Store-style app install / update / uninstall store
// (single unified Install action: Pending -> Downloading -> Installing ->
// Installed, with serial FIFO queue, cancel, update, uninstall & error retry)
// ---------------------------------------------------------------------------

sealed class const _InstallStatus() {
  bool get isInProgress =>
      this is _InstallPending ||
      this is _InstallDownloading ||
      this is _InstallInstalling ||
      this is _InstallUninstalling;
}

final class const _InstallNotInstalled() extends _InstallStatus;

final class const _InstallPending({
  required final PrototypeAppBuild build,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallDownloading({
  required final PrototypeAppBuild build,
  required final double progress,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallInstalling({
  required final PrototypeAppBuild build,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

final class const _InstallInstalled({
  required final String versionName,
  required final int versionCode,
}) extends _InstallStatus;

final class const _InstallUninstalling({
  required final _InstallInstalled previousInstalled,
}) extends _InstallStatus;

final class const _InstallFailed({
  required final String message,
  final _InstallInstalled? previousInstalled,
}) extends _InstallStatus;

typedef _QueuedInstall = ({
  PrototypeAppItem app,
  PrototypeAppBuild build,
  _InstallInstalled? previousInstalled,
});

class _InstallStore extends ChangeNotifier {
  new() {
    // Pre-seed realistic device state: one up-to-date installed app and one
    // installed app with a newer build available to update.
    _statuses["ru.itmo.campus"] = const _InstallInstalled(
      versionName: "3.5.0",
      versionCode: 350,
    );
    _statuses["com.metromaps.cityroute"] = const _InstallInstalled(
      versionName: "5.0.0",
      versionCode: 500,
    );
  }

  final Map<String, _InstallStatus> _statuses = {};
  final List<_QueuedInstall> _queue = [];
  String? _activePackage;
  Timer? _activeTimer;
  final Map<String, Timer> _uninstallTimers = {};

  _InstallStatus statusOf(String packageName) =>
      _statuses[packageName] ?? const _InstallNotInstalled();

  bool hasUpdateAvailable(PrototypeAppItem app, {PrototypeAppBuild? build}) {
    final status = statusOf(app.packageName);
    if (status is! _InstallInstalled) return false;
    final targetBuild = build ?? _recommendedBuildForApp(app.id);
    return targetBuild != null && targetBuild.versionCode > status.versionCode;
  }

  /// Starts a unified Google Play-style install or update flow:
  /// Pending -> Downloading (0%..100%) -> Installing -> Installed.
  void install(PrototypeAppItem app, {PrototypeAppBuild? build}) {
    final packageName = app.packageName;
    final current = statusOf(packageName);
    if (current.isInProgress) return;

    final previousInstalled = _installedSnapshotOf(current);
    final targetBuild = build ?? _recommendedBuildForApp(app.id);

    if (targetBuild == null) {
      _statuses[packageName] = _InstallFailed(
        message: "No compatible build available for ${app.name}.",
        previousInstalled: previousInstalled,
      );
      notifyListeners();
      return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    _statuses[packageName] = _InstallPending(
      build: targetBuild,
      previousInstalled: previousInstalled,
    );
    _queue.add((
      app: app,
      build: targetBuild,
      previousInstalled: previousInstalled,
    ));
    notifyListeners();

    if (_activePackage == null) {
      _processQueue();
    }
  }

  /// Cancels a pending or downloading install/update. Non-cancellable once
  /// OS installation has begun.
  void cancel(String packageName) {
    final current = statusOf(packageName);
    final _InstallInstalled? restore;
    switch (current) {
      case _InstallPending(:final previousInstalled):
        restore = previousInstalled;
      case _InstallDownloading(:final previousInstalled):
        restore = previousInstalled;
      default:
        return;
    }

    _queue.removeWhere((item) => item.app.packageName == packageName);
    final wasActive = _activePackage == packageName;
    if (wasActive) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }

    _restoreOrClear(packageName, restore);
    notifyListeners();

    if (wasActive) {
      _processQueue();
    }
  }

  /// Uninstalls an installed app with an async uninstalling phase.
  void uninstall(String packageName) {
    final current = statusOf(packageName);
    final installed = _installedSnapshotOf(current);
    if (installed == null || current.isInProgress) return;

    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = _InstallUninstalling(previousInstalled: installed);
    notifyListeners();

    _uninstallTimers[packageName] = Timer(
      const Duration(milliseconds: 600),
      () {
        _uninstallTimers.remove(packageName);
        _statuses.remove(packageName);
        notifyListeners();
      },
    );
  }

  void dismissError(String packageName) {
    final current = statusOf(packageName);
    if (current is! _InstallFailed) return;
    _restoreOrClear(packageName, current.previousInstalled);
    notifyListeners();
  }

  void simulateUpdateAvailable(PrototypeAppItem app) {
    final packageName = app.packageName;
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = const _InstallInstalled(
      versionName: "1.0.0",
      versionCode: 1,
    );
    notifyListeners();
    _processQueue();
  }

  void simulateFailure(String packageName, String message) {
    final previousInstalled = _installedSnapshotOf(statusOf(packageName));
    _cancelIfActiveOrQueued(packageName);
    _uninstallTimers.remove(packageName)?.cancel();
    _statuses[packageName] = _InstallFailed(
      message: message,
      previousInstalled: previousInstalled,
    );
    notifyListeners();
    _processQueue();
  }

  void openApp(PrototypeAppItem app) {
    final installed = _installedSnapshotOf(statusOf(app.packageName));
    if (installed != null) {
      Toast.show("Opening ${app.name}...", cancelCurrent: true);
    } else {
      Toast.show("Unable to open ${app.name}.", cancelCurrent: true);
    }
  }

  void _processQueue() {
    if (_activePackage != null || _queue.isEmpty) return;

    final next = _queue.removeAt(0);
    final packageName = next.app.packageName;
    final targetBuild = next.build;
    final previousInstalled = next.previousInstalled;
    _activePackage = packageName;

    // Brief "Pending..." phase before bytes start streaming.
    _activeTimer = Timer(const Duration(milliseconds: 450), () {
      if (_activePackage != packageName) return;

      const totalSteps = 10;
      var step = 0;
      _statuses[packageName] = _InstallDownloading(
        build: targetBuild,
        progress: 0.0,
        previousInstalled: previousInstalled,
      );
      notifyListeners();

      void scheduleDownloadTick() {
        _activeTimer = Timer(const Duration(milliseconds: 220), () {
          if (_activePackage != packageName) return;
          step += 1;
          if (step < totalSteps) {
            _statuses[packageName] = _InstallDownloading(
              build: targetBuild,
              progress: step / totalSteps,
              previousInstalled: previousInstalled,
            );
            notifyListeners();
            scheduleDownloadTick();
          } else {
            // Seamlessly hand off to the OS package installer.
            _statuses[packageName] = _InstallInstalling(
              build: targetBuild,
              previousInstalled: previousInstalled,
            );
            notifyListeners();

            _activeTimer = Timer(const Duration(milliseconds: 900), () {
              if (_activePackage != packageName) return;
              _activeTimer = null;
              _activePackage = null;
              _statuses[packageName] = _InstallInstalled(
                versionName: targetBuild.versionName,
                versionCode: targetBuild.versionCode,
              );
              notifyListeners();
              _processQueue();
            });
          }
        });
      }

      scheduleDownloadTick();
    });
  }

  void _cancelIfActiveOrQueued(String packageName) {
    _queue.removeWhere((item) => item.app.packageName == packageName);
    if (_activePackage == packageName) {
      _activeTimer?.cancel();
      _activeTimer = null;
      _activePackage = null;
    }
  }

  void _restoreOrClear(String packageName, _InstallInstalled? installed) {
    if (installed != null) {
      _statuses[packageName] = installed;
    } else {
      _statuses.remove(packageName);
    }
  }

  static _InstallInstalled? _installedSnapshotOf(_InstallStatus status) =>
      switch (status) {
        final _InstallInstalled installed => installed,
        _InstallPending(:final previousInstalled) ||
        _InstallDownloading(:final previousInstalled) ||
        _InstallInstalling(:final previousInstalled) ||
        _InstallFailed(:final previousInstalled) => previousInstalled,
        _InstallUninstalling(:final previousInstalled) => previousInstalled,
        _InstallNotInstalled() => null,
      };

  @override
  void dispose() {
    _activeTimer?.cancel();
    _activeTimer = null;
    _activePackage = null;
    _queue.clear();
    for (final timer in _uninstallTimers.values) {
      timer.cancel();
    }
    _uninstallTimers.clear();
    super.dispose();
  }
}

class _InstallStoreScope extends InheritedNotifier<_InstallStore> {
  const new({required super.notifier, required super.child});

  static _InstallStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InstallStoreScope>()!
      .notifier!;
}

// ---------------------------------------------------------------------------
// Shared screen-state helpers + MenuAnchor + pagination footer
// ---------------------------------------------------------------------------

enum _ScreenState(final String label) {
  content("State: Content"),
  loading("State: Loading"),
  empty("State: Empty"),
  paginationError("State: Pagination error"),
  error("State: Error"),
}

typedef _MenuAction = ({String label, IconData icon, VoidCallback onPressed});

_MenuAction _switchDataSourceMenuAction(BuildContext context) {
  final config = _PrototypeConfigScope.read(context);
  return config.isBackend
      ? (
          label: "Switch to PoC Data",
          icon: MaterialSymbols.science_rounded,
          onPressed: () => config.setDataSource(.poc),
        )
      : (
          label: "Switch to Real Backend",
          icon: MaterialSymbols.cloud_rounded,
          onPressed: () => config.setDataSource(.backend),
        );
}

_MenuAction _serverUrlMenuAction(BuildContext context) => (
  label: "Server URL...",
  icon: MaterialSymbols.dns_rounded,
  onPressed: () => unawaited(_showServerUrlDialog(context)),
);

class const _ActionMenu({required final List<_MenuAction> actions})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return MenuAnchor(
      animated: true,
      style: LegacyThemeFactory.createMenuStyle(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
      ),
      builder: (context, controller, child) => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: IconButton(
          style: LegacyThemeFactory.createIconButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            color: .standard,
            tapTargetSize: .shrinkWrap,
          ),
          tooltip: "More options",
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const MoreVertIcon(),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < actions.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == actions.length - 1,
            ),
            onPressed: actions[i].onPressed,
            leadingIcon: Icon(actions[i].icon),
            child: Text(actions[i].label),
          ),
      ],
    );
  }
}

class const _ScreenStateMenu({
  required final _ScreenState current,
  required final ValueChanged<_ScreenState> onChanged,
  final List<_ScreenState> states = const [.content, .loading, .error],
  final List<_MenuAction> extraActions = const [],
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final totalCount = states.length + extraActions.length;

    return MenuAnchor(
      animated: true,
      style: LegacyThemeFactory.createMenuStyle(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
      ),
      builder: (context, controller, child) => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: IconButton(
          style: LegacyThemeFactory.createIconButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            color: .standard,
            tapTargetSize: .shrinkWrap,
          ),
          tooltip: "Preview screen state",
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          icon: const MoreVertIcon(),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < states.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == totalCount - 1,
              isSelected: states[i] == current,
            ),
            onPressed: () => onChanged(states[i]),
            leadingIcon: states[i] == current
                ? const Icon(MaterialSymbols.check_rounded)
                : const SizedBox.square(dimension: 24.0),
            child: Text(states[i].label),
          ),
        for (var j = 0; j < extraActions.length; j++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: states.isEmpty && j == 0,
              isLast: states.length + j == totalCount - 1,
            ),
            onPressed: extraActions[j].onPressed,
            leadingIcon: Icon(extraActions[j].icon),
            child: Text(extraActions[j].label),
          ),
      ],
    );
  }
}

class const _PaginationFooter({
  required final bool isLoadingMore,
  required final bool hasError,
  final String? errorMessage,
  required final bool hasMore,
  required final VoidCallback onLoadMore,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    if (isLoadingMore) {
      return Padding(
        padding: const .symmetric(vertical: 16.0),
        child: Flex.horizontal(
          mainAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(
                value: null,
                strokeWidth: 2.0,
                color: colorTheme.primary,
              ),
            ),
            Text(
              "Loading more apps...",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (hasError) {
      return Padding(
        padding: const .fromLTRB(8.0, 8.0, 8.0, 8.0),
        child: _InlineErrorBanner(
          message: errorMessage ?? "Couldn't load more apps.",
          onRetry: onLoadMore,
        ),
      );
    }

    if (!hasMore) return const SizedBox.shrink();

    return Padding(
      padding: const .symmetric(vertical: 12.0),
      child: Align.center(
        child: SizedTouchTarget(
          minimumSize: const .square(48.0),
          child: FilledButton(
            style: LegacyThemeFactory.createButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              size: .small,
              color: .tonal,
              tapTargetSize: .shrinkWrap,
            ),
            onPressed: onLoadMore,
            child: const Text("Load more"),
          ),
        ),
      ),
    );
  }
}

class const _InlineErrorBanner({
  required final String message,
  required final VoidCallback onRetry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return Surface(
      clipBehavior: .antiAlias,
      shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
      color: colorTheme.errorContainer,
      child: Padding(
        padding: const .symmetric(horizontal: 16.0, vertical: 12.0),
        child: Flex.horizontal(
          spacing: 12.0,
          children: [
            Icon(
              MaterialSymbols.error_rounded,
              size: 20.0,
              opticalSize: 20.0,
              color: colorTheme.onErrorContainer,
            ),
            Flexible.tight(
              child: Text(
                message,
                style: typescaleTheme.bodyMedium.toTextStyle(
                  color: colorTheme.onErrorContainer,
                ),
              ),
            ),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .extraSmall,
                  color: .filled,
                  containerColor: colorTheme.error,
                  contentColor: colorTheme.onError,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: onRetry,
                child: const Text("Retry"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _ErrorStateView({
  required final VoidCallback onRetry,
  final String? message,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Align.center(
      child: Padding(
        padding: const .all(24.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SizedBox.square(
              dimension: 64.0,
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: colorTheme.errorContainer,
                child: Align.center(
                  child: Icon(
                    MaterialSymbols.error_rounded,
                    size: 32.0,
                    opticalSize: 32.0,
                    color: colorTheme.onErrorContainer,
                  ),
                ),
              ),
            ),
            Text(
              "Failed to load data",
              style: typescaleTheme.titleMedium.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              message ?? "Something went wrong. Please try again.",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 4.0),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: LegacyThemeFactory.createButtonStyle(
                  colorTheme: colorTheme,
                  elevationTheme: elevationTheme,
                  shapeTheme: shapeTheme,
                  stateTheme: stateTheme,
                  typescaleTheme: typescaleTheme,
                  size: .small,
                  color: .tonal,
                  tapTargetSize: .shrinkWrap,
                ),
                onPressed: onRetry,
                child: const Text("Retry"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable Sliver App Bar (wired to SliverHeader + pull-to-refresh bottom)
// ---------------------------------------------------------------------------

class const _PrototypeAppBar({
  required final Widget title,
  final Widget? leading,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_PrototypeAppBar> createState() => _PrototypeAppBarState();
}

class _PrototypeAppBarState extends State<_PrototypeAppBar> {
  late EdgeInsets _padding;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left,
                _padding.top,
                _padding.right,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: Flex.horizontal(
                      children: [
                        if (widget.leading case final leading?) ...[
                          const SizedBox(width: 8.0),
                          leading,
                          const SizedBox(width: 8.0),
                        ] else
                          const SizedBox(width: 24.0),
                        Flexible.tight(child: widget.title),
                        for (final action in widget.actions) ...[
                          const SizedBox(width: 8.0),
                          action,
                        ],
                        const SizedBox(width: 8.0),
                      ],
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static const _height = 64.0;
}

// ---------------------------------------------------------------------------
// Home App Bar Launch Animation (Motor 2.0 · single Ticker · zero rebuilds)
// ---------------------------------------------------------------------------

final class const _NormalizedAxisConverter({
  required final double start,
  required final double end,
  required final double min,
  required final double max,
}) extends MotionConverter<double> with ComparableMotionConverter<double> {
  this : assert(end > start), assert(min <= start), assert(max >= end);

  double get _span => end - start;

  @override
  List<MotionDimension> get dimensions => [
    MotionDimension.bounded((min - start) / _span, (max - start) / _span),
  ];

  @override
  List<double> normalize(double value) => [(value - start) / _span];

  @override
  double denormalize(List<double> values) => start + values[0] * _span;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NormalizedAxisConverter &&
          other.start == start &&
          other.end == end &&
          other.min == min &&
          other.max == max;

  @override
  int get hashCode => Object.hash(start, end, min, max);
}

const _homeLogoText = "ITMO.Market";
const _homeLogoFontFamily = "Google Sans Flex";
const _homeLogoRond = 100.0;
const _homeLogoStartWght = 1.0;
const _homeLogoEndWght = 1000.0;
const _homeLogoStartWdth = 25.0;
const _homeLogoEndWdth = 100.0;
const _homeLogoMaxWdth = 151.0;

const _unitIntervalConverter = _NormalizedAxisConverter(
  start: 0.0,
  end: 1.0,
  min: 0.0,
  max: 1.0,
);

TextStyle _buildHomeLogoTextStyle({
  required TextGeometry geometry,
  Color? color,
  required double wght,
  required double wdth,
}) => TextStyle(
  inherit: false,
  fontFamily: _homeLogoFontFamily,
  fontSize: geometry.size,
  height: geometry.lineHeight / geometry.size,
  letterSpacing: geometry.tracking,
  color: color,
  fontVariations: [
    const FontVariation("ROND", _homeLogoRond),
    FontVariation("wght", wght),
    FontVariation("wdth", wdth),
    FontVariation("opsz", geometry.size),
  ],
);

class const _AnimatedHomeAppBar({
  final Object? restartTrigger,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<_AnimatedHomeAppBar> createState() => _AnimatedHomeAppBarState();
}

class _AnimatedHomeAppBarState extends State<_AnimatedHomeAppBar>
    with SingleTickerProviderStateMixin {
  static const _height = 64.0;
  static const _layoutRevealDelay = Duration(milliseconds: 420);
  static const _logoFontMotion = MaterialSpringMotion.expressiveSpatialSlow();

  static final _logoOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.logoOpacity",
  );
  static final _logoWghtTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWght,
      end: _homeLogoEndWght,
      min: _homeLogoStartWght,
      max: _homeLogoEndWght,
    ),
    initial: _homeLogoStartWght,
    debugLabel: "homeAppBar.logoWght",
  );
  static final _logoWdthTrack = Track<double>(
    const _NormalizedAxisConverter(
      start: _homeLogoStartWdth,
      end: _homeLogoEndWdth,
      min: _homeLogoStartWdth,
      max: _homeLogoMaxWdth,
    ),
    initial: _homeLogoStartWdth,
    debugLabel: "homeAppBar.logoWdth",
  );
  static final _layoutProgressTrack = Track<double>(
    .single,
    initial: 0.0,
    debugLabel: "homeAppBar.layoutProgress",
  );
  static final _actionsOpacityTrack = Track<double>(
    _unitIntervalConverter,
    initial: 0.0,
    debugLabel: "homeAppBar.actionsOpacity",
  );

  late final TrackController _controller;
  late EdgeInsets _padding;

  void _playLaunchAnimation() {
    unawaited(
      _controller.animate([
        _logoOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsFast()),
        ]),
        _logoWghtTrack([const .to(_homeLogoEndWght, motion: _logoFontMotion)]),
        _logoWdthTrack([const .to(_homeLogoEndWdth, motion: _logoFontMotion)]),
        _layoutProgressTrack([
          const .to(
            1.0,
            motion: MaterialSpringMotion.expressiveSpatialDefault(),
          ),
        ], delay: _layoutRevealDelay),
        _actionsOpacityTrack([
          const .to(1.0, motion: MaterialSpringMotion.expressiveEffectsSlow()),
        ], delay: _layoutRevealDelay),
      ]),
    );
  }

  void _restartLaunchAnimation() {
    _controller.set([
      _logoOpacityTrack.value(0.0),
      _logoWghtTrack.value(_homeLogoStartWght),
      _logoWdthTrack.value(_homeLogoStartWdth),
      _layoutProgressTrack.value(0.0),
      _actionsOpacityTrack.value(0.0),
    ]);
    _playLaunchAnimation();
  }

  @override
  void initState() {
    super.initState();
    _controller = TrackController(
      vsync: this,
      velocityTracking: const .off(),
      debugLabel: "homeAppBar",
    );
    _playLaunchAnimation();
  }

  @override
  void didUpdateWidget(_AnimatedHomeAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.restartTrigger != oldWidget.restartTrigger) {
      _restartLaunchAnimation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.paddingOf(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomHeight = widget.bottom?.preferredSize.height ?? 0.0;
    final extent = _padding.top + _height + bottomHeight;
    return SliverHeader(
      minExtent: extent,
      maxExtent: extent,
      pinned: true,
      builder: (context, shrinkOffset, overlapsContent) {
        final colorTheme = ColorTheme.of(context);
        final typescaleTheme = TypescaleTheme.of(context);
        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final logoGeometry = typescaleTheme.titleLargeEmphasized;

        return SizedBox(
          width: .infinity,
          height: extent,
          child: Surface(
            color: colorTheme.surfaceContainer,
            child: Padding(
              padding: .fromLTRB(
                _padding.left,
                _padding.top,
                _padding.right,
                0.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  SizedBox(
                    height: _height,
                    child: _AnimatedHomeAppBarLayout(
                      layoutProgressAnimation: _controller.animationOf(
                        _layoutProgressTrack,
                      ),
                      logoGeometry: logoGeometry,
                      textDirection: textDirection,
                      textScaler: textScaler,
                      logo: FadeTransition(
                        opacity: _controller.animationOf(_logoOpacityTrack),
                        child: _VariableFontLogo(
                          geometry: logoGeometry,
                          color: colorTheme.primary,
                          wghtAnimation: _controller.animationOf(
                            _logoWghtTrack,
                          ),
                          wdthAnimation: _controller.animationOf(
                            _logoWdthTrack,
                          ),
                          textDirection: textDirection,
                          textScaler: textScaler,
                        ),
                      ),
                      actions: FadeTransition(
                        opacity: _controller.animationOf(_actionsOpacityTrack),
                        child: Flex.horizontal(
                          mainAxisSize: .min,
                          spacing: 8.0,
                          children: widget.actions,
                        ),
                      ),
                    ),
                  ),
                  if (widget.bottom case final bottom?)
                    SizedBox(
                      width: .infinity,
                      height: bottomHeight,
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class const _VariableFontLogo({
  required final TextGeometry geometry,
  required final Color color,
  required final Animation<double> wghtAnimation,
  required final Animation<double> wdthAnimation,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
}) extends LeafRenderObjectWidget {
  @override
  _RenderVariableFontLogo createRenderObject(BuildContext context) => .new(
    geometry: geometry,
    color: color,
    wghtAnimation: wghtAnimation,
    wdthAnimation: wdthAnimation,
    textDirection: textDirection,
    textScaler: textScaler,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderVariableFontLogo renderObject,
  ) {
    renderObject
      ..geometry = geometry
      ..color = color
      ..wghtAnimation = wghtAnimation
      ..wdthAnimation = wdthAnimation
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderVariableFontLogo({
  required var TextGeometry _geometry,
  required var Color _color,
  required var Animation<double> _wghtAnimation,
  required var Animation<double> _wdthAnimation,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox {
  final TextPainter _textPainter = TextPainter(
    textDirection: _textDirection,
    textScaler: _textScaler,
    maxLines: 1,
  );

  set geometry(TextGeometry value) {
    if (_geometry == value) return;
    _geometry = value;
    markNeedsLayout();
  }

  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsLayout();
  }

  set wghtAnimation(Animation<double> value) {
    if (_wghtAnimation == value) return;
    if (attached) {
      _wghtAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wghtAnimation = value;
    markNeedsLayout();
  }

  set wdthAnimation(Animation<double> value) {
    if (_wdthAnimation == value) return;
    if (attached) {
      _wdthAnimation.removeListener(_onAxisChanged);
      value.addListener(_onAxisChanged);
    }
    _wdthAnimation = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _textPainter.textDirection = value;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _textPainter.textScaler = value;
    markNeedsLayout();
  }

  void _onAxisChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _wghtAnimation.addListener(_onAxisChanged);
    _wdthAnimation.addListener(_onAxisChanged);
  }

  @override
  void detach() {
    _wghtAnimation.removeListener(_onAxisChanged);
    _wdthAnimation.removeListener(_onAxisChanged);
    super.detach();
  }

  TextSpan _buildSpan() => TextSpan(
    text: _homeLogoText,
    style: _buildHomeLogoTextStyle(
      geometry: _geometry,
      color: _color,
      wght: _wghtAnimation.value,
      wdth: _wdthAnimation.value,
    ),
  );

  @override
  void performLayout() {
    _textPainter
      ..text = _buildSpan()
      ..layout();
    size = constraints.constrain(_textPainter.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _textPainter.paint(context.canvas, offset);
  }

  @override
  void dispose() {
    _textPainter.dispose();
    super.dispose();
  }
}

enum _HomeAppBarSlot { logo, actions }

class const _AnimatedHomeAppBarLayout({
  required final Animation<double> layoutProgressAnimation,
  required final TextGeometry logoGeometry,
  required final TextDirection textDirection,
  required final TextScaler textScaler,
  required final Widget logo,
  required final Widget actions,
}) extends SlottedMultiChildRenderObjectWidget<_HomeAppBarSlot, RenderBox> {
  @override
  Iterable<_HomeAppBarSlot> get slots => _HomeAppBarSlot.values;

  @override
  Widget? childForSlot(_HomeAppBarSlot slot) => switch (slot) {
    .logo => logo,
    .actions => actions,
  };

  @override
  _RenderAnimatedHomeAppBarLayout createRenderObject(BuildContext context) =>
      .new(
        layoutProgressAnimation: layoutProgressAnimation,
        logoGeometry: logoGeometry,
        textDirection: textDirection,
        textScaler: textScaler,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAnimatedHomeAppBarLayout renderObject,
  ) {
    renderObject
      ..layoutProgressAnimation = layoutProgressAnimation
      ..logoGeometry = logoGeometry
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderAnimatedHomeAppBarLayout({
  required var Animation<double> _layoutProgressAnimation,
  required var TextGeometry _logoGeometry,
  required var TextDirection _textDirection,
  required var TextScaler _textScaler,
}) extends RenderBox
    with SlottedContainerRenderObjectMixin<_HomeAppBarSlot, RenderBox> {
  static const _barHeight = 64.0;
  static const _finalLogoStartInset = 24.0;
  static const _actionsEndInset = 8.0;

  final _clipRectLayer = LayerHandle<ClipRectLayer>();
  double? _cachedFinishedLogoWidth;

  RenderBox? get _logo => childForSlot(.logo);
  RenderBox? get _actions => childForSlot(.actions);

  set layoutProgressAnimation(Animation<double> value) {
    if (_layoutProgressAnimation == value) return;
    if (attached) {
      _layoutProgressAnimation.removeListener(_onProgressChanged);
      value.addListener(_onProgressChanged);
    }
    _layoutProgressAnimation = value;
    markNeedsLayout();
  }

  set logoGeometry(TextGeometry value) {
    if (_logoGeometry == value) return;
    _logoGeometry = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    _cachedFinishedLogoWidth = null;
    markNeedsLayout();
  }

  void _onProgressChanged() => markNeedsLayout();

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _layoutProgressAnimation.addListener(_onProgressChanged);
  }

  @override
  void detach() {
    _layoutProgressAnimation.removeListener(_onProgressChanged);
    super.detach();
  }

  double _measureFinishedLogoWidth() {
    if (_cachedFinishedLogoWidth case final cached?) return cached;
    final painter = TextPainter(
      textDirection: _textDirection,
      textScaler: _textScaler,
      maxLines: 1,
      text: TextSpan(
        text: _homeLogoText,
        style: _buildHomeLogoTextStyle(
          geometry: _logoGeometry,
          wght: _homeLogoEndWght,
          wdth: _homeLogoEndWdth,
        ),
      ),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return _cachedFinishedLogoWidth = width;
  }

  @override
  void performLayout() {
    final barWidth = constraints.hasBoundedWidth ? constraints.maxWidth : 412.0;
    final barHeight = constraints.constrainHeight(_barHeight);
    size = Size(barWidth, barHeight);

    final loose = BoxConstraints(maxWidth: barWidth, maxHeight: barHeight);
    final logo = _logo;
    final actions = _actions;
    logo?.layout(loose, parentUsesSize: true);
    actions?.layout(loose, parentUsesSize: true);

    final finalLogoWidth = _measureFinishedLogoWidth();
    final coupledDeltaX = math.max(
      0.0,
      (barWidth - finalLogoWidth) / 2.0 - _finalLogoStartInset,
    );
    final sharedShift = coupledDeltaX * (1.0 - _layoutProgressAnimation.value);
    final isRtl = _textDirection == .rtl;

    if (logo != null) {
      final finalLogoCenterX = isRtl
          ? barWidth - _finalLogoStartInset - finalLogoWidth / 2.0
          : _finalLogoStartInset + finalLogoWidth / 2.0;
      final movingCenterX = isRtl
          ? finalLogoCenterX - sharedShift
          : finalLogoCenterX + sharedShift;
      final logoX = movingCenterX - logo.size.width / 2.0;
      final logoY = (barHeight - logo.size.height) / 2.0;
      (logo.parentData! as BoxParentData).offset = Offset(logoX, logoY);
    }

    if (actions != null) {
      final actionsX = isRtl
          ? _actionsEndInset - sharedShift
          : barWidth - _actionsEndInset - actions.size.width + sharedShift;
      final actionsY = (barHeight - actions.size.height) / 2.0;
      (actions.parentData! as BoxParentData).offset = Offset(
        actionsX,
        actionsY,
      );
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintSlot(PaintingContext context, Offset offset) {
      for (final child in children) {
        final parentData = child.parentData! as BoxParentData;
        context.paintChild(child, parentData.offset + offset);
      }
    }

    _clipRectLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      paintSlot,
      oldLayer: _clipRectLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hitTestChild(RenderBox? child) {
      if (child == null) return false;
      final parentData = child.parentData! as BoxParentData;
      return result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
    }

    return hitTestChild(_actions) || hitTestChild(_logo);
  }
}

class const _SearchButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          color: .filled,
          containerColor: colorTheme.surfaceContainerHighest,
          contentColor: colorTheme.onSurfaceVariant,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: onPressed,
        child: const Flex.horizontal(
          mainAxisSize: .min,
          spacing: 8.0,
          children: [SearchSparkIcon(opticalSize: 20.0), Text("Search")],
        ),
      ),
    );
  }
}

class const _BackIconButton({required final VoidCallback onPressed})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: IconButton(
        style: LegacyThemeFactory.createIconButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          color: .standard,
          tapTargetSize: .shrinkWrap,
        ),
        tooltip: "Back",
        onPressed: onPressed,
        icon: const Icon(MaterialSymbols.arrow_back_rounded),
      ),
    );
  }
}

PreferredSizeWidget _buildPullToRefreshBottom(
  BuildContext context,
  DefaultPullToRefreshController controller,
) => buildBottomPullToRefresh(
  context: context,
  states: controller,
  child: Align.center(
    child: PullToRefreshFadeTransition(
      states: controller,
      endFraction: 0.4,
      dismissedScale: 0.4,
      child: PullToRefreshLoadingIndicator(states: controller),
    ),
  ),
);

// ---------------------------------------------------------------------------
// 1. Onboarding Screen (includes ServerHealthCubit / GET /api/v1/health check)
// ---------------------------------------------------------------------------

enum _ServerHealthStatus(final String label) {
  checking("Health: Checking"),
  healthy("Health: Healthy"),
  unhealthy("Health: Unhealthy"),
}

class const OnboardingScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      switch (_PrototypeConfigScope.of(context).dataSource) {
        .poc => const _PocOnboardingScreen(),
        .backend => const _BackendOnboardingScreen(),
      };
}

class _PocOnboardingScreen extends StatefulWidget {
  const new();

  @override
  State<_PocOnboardingScreen> createState() => _PocOnboardingScreenState();
}

class _PocOnboardingScreenState extends State<_PocOnboardingScreen> {
  _ServerHealthStatus _healthStatus = .checking;
  Timer? _healthTimer;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  @override
  void dispose() {
    _healthTimer?.cancel();
    super.dispose();
  }

  void _checkHealth() {
    _healthTimer?.cancel();
    setState(() => _healthStatus = .checking);
    _healthTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _healthStatus = .healthy);
      }
    });
  }

  void _setPreviewHealth(_ServerHealthStatus status) {
    _healthTimer?.cancel();
    setState(() => _healthStatus = status);
  }

  void _openStore(BuildContext context) {
    _PrototypeConfigScope.read(context).markEnteredStore();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final switchAction = _switchDataSourceMenuAction(context);
    final totalCount = _ServerHealthStatus.values.length + 1;

    return _OnboardingView(
      healthStatus: _healthStatus,
      onRetry: _checkHealth,
      onExplore: () => _openStore(context),
      trailingMenu: MenuAnchor(
        animated: true,
        style: LegacyThemeFactory.createMenuStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
        ),
        builder: (context, controller, child) => SizedTouchTarget(
          minimumSize: const .square(48.0),
          child: IconButton(
            style: LegacyThemeFactory.createIconButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              color: .standard,
              tapTargetSize: .shrinkWrap,
            ),
            tooltip: "Preview server health",
            onPressed: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            icon: const MoreVertIcon(),
          ),
        ),
        menuChildren: [
          for (var i = 0; i < _ServerHealthStatus.values.length; i++)
            MenuItemButton(
              style: LegacyThemeFactory.createMenuButtonStyle(
                colorTheme: colorTheme,
                elevationTheme: elevationTheme,
                shapeTheme: shapeTheme,
                stateTheme: stateTheme,
                typescaleTheme: typescaleTheme,
                isFirst: i == 0,
                isLast: false,
                isSelected: _ServerHealthStatus.values[i] == _healthStatus,
              ),
              onPressed: () => _setPreviewHealth(_ServerHealthStatus.values[i]),
              leadingIcon: _ServerHealthStatus.values[i] == _healthStatus
                  ? const Icon(MaterialSymbols.check_rounded)
                  : const SizedBox.square(dimension: 24.0),
              child: Text(_ServerHealthStatus.values[i].label),
            ),
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: false,
              isLast: totalCount - 1 == _ServerHealthStatus.values.length,
            ),
            onPressed: switchAction.onPressed,
            leadingIcon: Icon(switchAction.icon),
            child: Text(switchAction.label),
          ),
        ],
      ),
    );
  }
}

class const _BackendOnboardingScreen() extends StatelessWidget {
  void _openStore(BuildContext context) {
    _PrototypeConfigScope.read(context).markEnteredStore();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ServerHealthCubit, ServerHealthState>(
        builder: (context, state) {
          final healthStatus = switch (state.status) {
            .initial || .checking => _ServerHealthStatus.checking,
            .healthy => _ServerHealthStatus.healthy,
            .unhealthy => _ServerHealthStatus.unhealthy,
          };
          return _OnboardingView(
            healthStatus: healthStatus,
            errorDetail: state.error?.message,
            showServerUrlChip: true,
            onRetry: () =>
                unawaited(context.read<ServerHealthCubit>().checkHealth()),
            onExplore: () => _openStore(context),
            trailingMenu: _ActionMenu(
              actions: [
                (
                  label: "Re-check server health",
                  icon: MaterialSymbols.refresh_rounded,
                  onPressed: () => unawaited(
                    context.read<ServerHealthCubit>().checkHealth(),
                  ),
                ),
                _serverUrlMenuAction(context),
                _switchDataSourceMenuAction(context),
              ],
            ),
          );
        },
      );
}

class const _OnboardingView({
  required final _ServerHealthStatus healthStatus,
  final String? errorDetail,
  final bool showServerUrlChip = false,
  required final VoidCallback onRetry,
  required final VoidCallback onExplore,
  required final Widget trailingMenu,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    final (
      statusColor,
      statusContentColor,
      statusText,
    ) = switch (healthStatus) {
      .checking => (
        colorTheme.surfaceContainerHigh,
        colorTheme.onSurfaceVariant,
        "Checking server status...",
      ),
      .healthy => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        "Server online",
      ),
      .unhealthy => (
        colorTheme.errorContainer,
        colorTheme.onErrorContainer,
        "Server unavailable",
      ),
    };

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(
          padding.left + 24.0,
          padding.top + 8.0,
          padding.right + 24.0,
          padding.bottom + 24.0,
        ),
        child: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            Align.centerEnd(child: trailingMenu),
            const Flexible.tight(child: SizedBox.shrink()),
            Align.center(
              child: SizedBox.square(
                dimension: 96.0,
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: colorTheme.primaryContainer,
                  child: Align.center(
                    child: Icon(
                      MaterialSymbols.storefront_rounded,
                      size: 48.0,
                      opticalSize: 48.0,
                      color: colorTheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              "Welcome to ITMO.Market",
              style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 12.0),
            Text(
              "Discover, download, and manage Android apps across Finance, "
              "Games, Government, Tools, and Transport.",
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 20.0),
            const Align.center(child: _DataSourceSegmentedSwitch()),
            const SizedBox(height: 16.0),
            Align.center(
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: statusColor,
                child: Padding(
                  padding: const .symmetric(horizontal: 14.0, vertical: 8.0),
                  child: Flex.horizontal(
                    mainAxisSize: .min,
                    spacing: 8.0,
                    children: [
                      switch (healthStatus) {
                        .checking => SizedBox.square(
                          dimension: 16.0,
                          child: CircularProgressIndicator(
                            value: null,
                            strokeWidth: 2.0,
                            color: statusContentColor,
                          ),
                        ),
                        .healthy => Icon(
                          MaterialSymbols.check_circle_rounded,
                          fill: 1.0,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                        .unhealthy => Icon(
                          MaterialSymbols.cloud_off_rounded,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                      },
                      Text(
                        statusText,
                        style: typescaleTheme.labelLarge.toTextStyle(
                          color: statusContentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (errorDetail case final errorDetail?
                when healthStatus == .unhealthy) ...[
              const SizedBox(height: 8.0),
              Text(
                errorDetail,
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.error,
                ),
                textAlign: .center,
                maxLines: 3,
                overflow: .ellipsis,
              ),
            ],
            if (showServerUrlChip) ...[
              const SizedBox(height: 12.0),
              const Align.center(child: _ServerUrlChip()),
            ],
            const Flexible.tight(child: SizedBox.shrink()),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: switch (healthStatus) {
                .unhealthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: onRetry,
                  child: const Text("Retry Connection"),
                ),
                .checking || .healthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .filled,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: healthStatus == .healthy ? onExplore : null,
                  child: const Text("Explore Apps"),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. App Showcase Screen (all apps or filtered by category, with pagination)
// ---------------------------------------------------------------------------

class StoreScreen extends StatelessWidget {
  const new({super.key, this.category, this.backendCategory});

  final PrototypeCategory? category;
  final AppCategory? backendCategory;

  @override
  Widget build(BuildContext context) =>
      switch (_PrototypeConfigScope.of(context).dataSource) {
        .poc => _PocStoreScreen(category: category),
        .backend => _BackendStoreScreen(category: backendCategory),
      };
}

class _PocStoreScreen extends StatefulWidget {
  const new({this.category});

  final PrototypeCategory? category;

  @override
  State<_PocStoreScreen> createState() => _PocStoreScreenState();
}

class _PocStoreScreenState extends State<_PocStoreScreen> {
  static const _pageSize = 6;

  _ScreenState _screenState = .content;
  String? _selectedCategorySlug;
  int _appBarRestartCount = 0;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _paginationTimer;

  @override
  void dispose() {
    _paginationTimer?.cancel();
    super.dispose();
  }

  PrototypeCategory? get _activeCategory =>
      widget.category ??
      switch (_selectedCategorySlug) {
        final slug? => _categoryBySlug(slug),
        null => null,
      };

  List<PrototypeAppItem> get _allMatchingApps => switch (_activeCategory) {
    final category? =>
      _apps.where((app) => app.categoryId == category.id).toList(),
    null => _apps,
  };

  List<PrototypeAppItem> get _pagedApps {
    final all = _allMatchingApps;
    if (_screenState == .empty) return const [];
    return all.take(_loadedCount).toList();
  }

  bool get _hasMore =>
      _screenState != .empty && _loadedCount < _allMatchingApps.length;

  void _selectCategorySlug(String? slug) {
    if (_selectedCategorySlug == slug) return;
    _paginationTimer?.cancel();
    setState(() {
      _selectedCategorySlug = slug;
      _loadedCount = _pageSize;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore || _screenState == .loading) return;
    _paginationTimer?.cancel();
    setState(() {
      _isLoadingMore = true;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
    _paginationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _loadedCount = (_loadedCount + _pageSize).clamp(
          0,
          _allMatchingApps.length,
        );
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  Future<void> _onRefresh() async {
    _paginationTimer?.cancel();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _screenState = .content;
        _loadedCount = _pageSize;
        _isLoadingMore = false;
      });
    }
  }

  void _openSearch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(category: _activeCategory),
      ),
    );
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final allApps = _allMatchingApps;
    final apps = _screenState == .loading ? allApps : _pagedApps;
    final totalCount = _screenState == .empty ? 0 : allApps.length;
    final hasPaginationError = _screenState == .paginationError;

    final Widget list = SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        widget.category == null ? 0.0 : 4.0,
        padding.right + 8.0,
        0.0,
      ),
      sliver: SliverPassthrough(
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
          child: BoxToSliverPassthrough(
            sliver: SliverList.separated(
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (context, index) {
                final app = apps[index];
                return _PocAppListItem(
                  key: ValueKey(app.id),
                  app: app,
                  isFirst: index == 0,
                  isLast: index == apps.length - 1,
                  onTap: () => _openAppDetail(app),
                );
              },
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom + 8.0),
        child: DefaultPullToRefresh(
          onRefresh: _onRefresh,
          builder: (context, controller) =>
              NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: CustomScrollView(
                  physics: AlwaysScrollableScrollPhysics(
                    parent: controller.createScrollPhysics(),
                  ),
                  slivers: [
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        final appBarActions = <Widget>[
                          _SearchButton(onPressed: _openSearch),
                          _ScreenStateMenu(
                            current: _screenState,
                            states: const [
                              .content,
                              .loading,
                              .empty,
                              .paginationError,
                              .error,
                            ],
                            extraActions: [
                              if (widget.category == null)
                                (
                                  label: "Restart app bar animation",
                                  icon: MaterialSymbols.replay_rounded,
                                  onPressed: () =>
                                      setState(() => _appBarRestartCount += 1),
                                ),
                              _switchDataSourceMenuAction(context),
                            ],
                            onChanged: (state) {
                              _paginationTimer?.cancel();
                              setState(() {
                                _screenState = state;
                                _isLoadingMore = false;
                                if (state == .paginationError) {
                                  _loadedCount = _pageSize;
                                }
                              });
                            },
                          ),
                        ];
                        final bottom = _buildPullToRefreshBottom(
                          context,
                          controller,
                        );
                        return switch (widget.category) {
                          final category? => _PrototypeAppBar(
                            leading: _BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            title: Text(
                              category.name,
                              style: typescaleTheme.titleLarge.toTextStyle(
                                color: colorTheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: .ellipsis,
                            ),
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                          null => _AnimatedHomeAppBar(
                            restartTrigger: _appBarRestartCount,
                            actions: appBarActions,
                            bottom: bottom,
                          ),
                        };
                      },
                    ),
                    if (widget.category == null)
                      const SliverToBoxAdapter(child: _DataSourceBar()),
                    ...switch (_screenState) {
                      .error => [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorStateView(
                            onRetry: () =>
                                setState(() => _screenState = .content),
                          ),
                        ),
                      ],
                      .content || .loading || .empty || .paginationError => [
                        if (widget.category == null) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 16.0,
                                4.0,
                                padding.right + 16.0,
                                4.0,
                              ),
                              child: Flex.horizontal(
                                spacing: 12.0,
                                children: [
                                  Flexible.tight(
                                    child: Text(
                                      _screenState == .loading
                                          ? "Apps"
                                          : "Apps · $totalCount",
                                      style: typescaleTheme
                                          .titleMediumEmphasized
                                          .toTextStyle(
                                            color: colorTheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: TextButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .extraSmall,
                                            color: .text,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: _openCategories,
                                      child: const Flex.horizontal(
                                        mainAxisSize: .min,
                                        spacing: 4.0,
                                        children: [
                                          Icon(
                                            MaterialSymbols.category_rounded,
                                            fill: 1.0,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                          Text("Categories"),
                                          Icon(
                                            MaterialSymbols
                                                .chevron_forward_rounded,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: 44.0,
                              child: ListView(
                                scrollDirection: .horizontal,
                                padding: .fromLTRB(
                                  padding.left + 12.0,
                                  0.0,
                                  padding.right + 12.0,
                                  8.0,
                                ),
                                children: [
                                  _CategoryFilterChip(
                                    label: "All",
                                    selected: _selectedCategorySlug == null,
                                    onPressed: () => _selectCategorySlug(null),
                                  ),
                                  for (final category in _categories) ...[
                                    const SizedBox(width: 8.0),
                                    _CategoryFilterChip(
                                      label: category.name,
                                      selected:
                                          _selectedCategorySlug ==
                                          category.slug,
                                      onPressed: () =>
                                          _selectCategorySlug(category.slug),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (apps.isEmpty && _screenState != .loading)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Align.center(
                              child: Text(
                                "No apps found.",
                                style: typescaleTheme.bodyLarge.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else ...[
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => SliverSkeletonizer(
                              enabled:
                                  _screenState == .loading ||
                                  controller.isRefreshing,
                              child: list,
                            ),
                          ),
                          if (_screenState != .loading)
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: .fromLTRB(
                                  padding.left,
                                  0.0,
                                  padding.right,
                                  0.0,
                                ),
                                child: _PaginationFooter(
                                  isLoadingMore: _isLoadingMore,
                                  hasError: hasPaginationError,
                                  hasMore: _hasMore,
                                  onLoadMore: _loadNextPage,
                                ),
                              ),
                            ),
                        ],
                      ],
                    },
                  ],
                ),
              ),
        ),
      ),
    );
  }
}

class const _BackendStoreScreen({final AppCategory? category})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppsBloc>(
    create: (context) => AppsBloc(
      appRepository: context.read<AppRepository>(),
      categorySlug: category?.slug,
    )..add(AppsStarted(categorySlug: category?.slug)),
    child: _BackendStoreView(category: category),
  );
}

class _BackendStoreView extends StatefulWidget {
  const new({this.category});

  final AppCategory? category;

  @override
  State<_BackendStoreView> createState() => _BackendStoreViewState();
}

class _BackendStoreViewState extends State<_BackendStoreView> {
  int _appBarRestartCount = 0;

  @override
  void initState() {
    super.initState();
    final categoriesCubit = context.read<CategoriesCubit>();
    if (categoriesCubit.state.status == .initial) {
      unawaited(categoriesCubit.load());
    }
  }

  bool _onScrollNotification(ScrollNotification notification, AppsState state) {
    if (state.status == .success &&
        !state.isLoadingMore &&
        state.hasMore &&
        state.paginationError == null &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      context.read<AppsBloc>().add(const AppsNextPageRequested());
    }
    return false;
  }

  Future<void> _onRefresh() async {
    final appsBloc = context.read<AppsBloc>();
    final categoriesCubit = context.read<CategoriesCubit>();
    final appsDone = appsBloc.stream
        .firstWhere((state) => !state.isRefreshing && !state.isLoading)
        .then<void>((_) {}, onError: (_, _) {});
    appsBloc.add(const AppsRefreshed());
    await Future.wait<void>([
      appsDone,
      if (widget.category == null) categoriesCubit.refresh(),
    ]);
  }

  void _openSearch(AppCategory? activeCategory) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppSearchScreen(backendCategory: activeCategory),
      ),
    );
  }

  void _openCategories() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CategoriesScreen()));
  }

  void _openAppDetail(AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AppDetailScreen(backendApp: app)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final appsState = context.watch<AppsBloc>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;
    final activeCategory =
        widget.category ??
        (appsState.categorySlug != null
            ? categoriesState.categoryBySlug(appsState.categorySlug!)
            : null);

    final isInitialLoading =
        appsState.status == .initial || appsState.isLoading;
    final isHardFailure =
        appsState.status == .failure && appsState.apps.isEmpty;

    Widget buildSkeletonList() {
      final placeholders = _skeletonAppPlaceholders;
      return SliverPadding(
        padding: .fromLTRB(
          padding.left + 8.0,
          widget.category == null ? 0.0 : 4.0,
          padding.right + 8.0,
          0.0,
        ),
        sliver: SliverPassthrough(
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            child: BoxToSliverPassthrough(
              sliver: SliverList.separated(
                itemCount: placeholders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                itemBuilder: (context, index) => _AppListItem(
                  app: placeholders[index],
                  installState: const _InstallViewNotInstalled(),
                  installActions: _InstallActions.empty,
                  isFirst: index == 0,
                  isLast: index == placeholders.length - 1,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget buildRealList() {
      final apps = appsState.apps;
      return SliverPadding(
        padding: .fromLTRB(
          padding.left + 8.0,
          widget.category == null ? 0.0 : 4.0,
          padding.right + 8.0,
          0.0,
        ),
        sliver: SliverPassthrough(
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            child: BoxToSliverPassthrough(
              sliver: SliverList.separated(
                itemCount: apps.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                itemBuilder: (context, index) {
                  final app = apps[index];
                  final categoryName =
                      categoriesState.categoryById(app.categoryId)?.name ??
                      widget.category?.name ??
                      "";
                  return _BackendAppListItem(
                    key: ValueKey(app.id),
                    app: app,
                    categoryName: categoryName,
                    isFirst: index == 0,
                    isLast: index == apps.length - 1,
                    onTap: () => _openAppDetail(app),
                  );
                },
              ),
            ),
          ),
        ),
      );
    }

    return BlocListener<AppsBloc, AppsState>(
      listenWhen: (previous, current) =>
          previous.apps != current.apps && current.apps.isNotEmpty,
      listener: (context, state) {
        context.read<AppInstallBloc>().add(
          AppInstallPackagesSynced(
            packageNames: [for (final app in state.apps) app.packageName],
          ),
        );
      },
      child: Scaffold(
        body: Padding(
          padding: .fromLTRB(0.0, 0.0, 0.0, padding.bottom + 8.0),
          child: DefaultPullToRefresh(
            onRefresh: _onRefresh,
            builder: (context, controller) =>
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) =>
                      _onScrollNotification(notification, appsState),
                  child: CustomScrollView(
                    physics: AlwaysScrollableScrollPhysics(
                      parent: controller.createScrollPhysics(),
                    ),
                    slivers: [
                      ListenableBuilder(
                        listenable: controller,
                        builder: (context, _) {
                          final appBarActions = <Widget>[
                            _SearchButton(
                              onPressed: () => _openSearch(activeCategory),
                            ),
                            _ActionMenu(
                              actions: [
                                if (widget.category == null)
                                  (
                                    label: "Restart app bar animation",
                                    icon: MaterialSymbols.replay_rounded,
                                    onPressed: () => setState(
                                      () => _appBarRestartCount += 1,
                                    ),
                                  ),
                                _serverUrlMenuAction(context),
                                _switchDataSourceMenuAction(context),
                              ],
                            ),
                          ];
                          final bottom = _buildPullToRefreshBottom(
                            context,
                            controller,
                          );
                          return switch (widget.category) {
                            final category? => _PrototypeAppBar(
                              leading: _BackIconButton(
                                onPressed: () => Navigator.pop(context),
                              ),
                              title: Text(
                                category.name,
                                style: typescaleTheme.titleLarge.toTextStyle(
                                  color: colorTheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: .ellipsis,
                              ),
                              actions: appBarActions,
                              bottom: bottom,
                            ),
                            null => _AnimatedHomeAppBar(
                              restartTrigger: _appBarRestartCount,
                              actions: appBarActions,
                              bottom: bottom,
                            ),
                          };
                        },
                      ),
                      if (widget.category == null)
                        const SliverToBoxAdapter(child: _DataSourceBar()),
                      if (isHardFailure)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorStateView(
                            message: appsState.error?.message,
                            onRetry: () {
                              context.read<AppsBloc>().add(
                                AppsStarted(
                                  categorySlug: appsState.categorySlug,
                                ),
                              );
                              if (widget.category == null &&
                                  categoriesState.categories.isEmpty) {
                                unawaited(
                                  context.read<CategoriesCubit>().refresh(),
                                );
                              }
                            },
                          ),
                        )
                      else ...[
                        if (widget.category == null) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 16.0,
                                4.0,
                                padding.right + 16.0,
                                4.0,
                              ),
                              child: Flex.horizontal(
                                spacing: 12.0,
                                children: [
                                  Flexible.tight(
                                    child: Text(
                                      isInitialLoading
                                          ? "Apps"
                                          : "Apps · ${appsState.totalCount}",
                                      style: typescaleTheme
                                          .titleMediumEmphasized
                                          .toTextStyle(
                                            color: colorTheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: TextButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .extraSmall,
                                            color: .text,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: _openCategories,
                                      child: const Flex.horizontal(
                                        mainAxisSize: .min,
                                        spacing: 4.0,
                                        children: [
                                          Icon(
                                            MaterialSymbols.category_rounded,
                                            fill: 1.0,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                          Text("Categories"),
                                          Icon(
                                            MaterialSymbols
                                                .chevron_forward_rounded,
                                            opticalSize: 20.0,
                                            size: 20.0,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (categoriesState.categories.isNotEmpty)
                            SliverToBoxAdapter(
                              child: SizedBox(
                                height: 44.0,
                                child: ListView(
                                  scrollDirection: .horizontal,
                                  padding: .fromLTRB(
                                    padding.left + 12.0,
                                    0.0,
                                    padding.right + 12.0,
                                    8.0,
                                  ),
                                  children: [
                                    _CategoryFilterChip(
                                      label: "All",
                                      selected: appsState.categorySlug == null,
                                      onPressed: () =>
                                          context.read<AppsBloc>().add(
                                            const AppsCategoryChanged(
                                              categorySlug: null,
                                            ),
                                          ),
                                    ),
                                    for (final category
                                        in categoriesState.categories) ...[
                                      const SizedBox(width: 8.0),
                                      _CategoryFilterChip(
                                        label: category.name,
                                        selected:
                                            appsState.categorySlug ==
                                            category.slug,
                                        onPressed: () =>
                                            context.read<AppsBloc>().add(
                                              AppsCategoryChanged(
                                                categorySlug: category.slug,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                        if (appsState.status == .failure &&
                            appsState.apps.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left + 8.0,
                                0.0,
                                padding.right + 8.0,
                                8.0,
                              ),
                              child: _InlineErrorBanner(
                                message:
                                    appsState.error?.message ??
                                    "Couldn't refresh apps.",
                                onRetry: () => context.read<AppsBloc>().add(
                                  const AppsRefreshed(),
                                ),
                              ),
                            ),
                          ),
                        if (appsState.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Align.center(
                              child: Text(
                                "No apps found.",
                                style: typescaleTheme.bodyLarge.toTextStyle(
                                  color: colorTheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else if (isInitialLoading)
                          SliverSkeletonizer(
                            enabled: true,
                            child: buildSkeletonList(),
                          )
                        else ...[
                          ListenableBuilder(
                            listenable: controller,
                            builder: (context, _) => SliverSkeletonizer(
                              enabled:
                                  appsState.isRefreshing ||
                                  controller.isRefreshing,
                              child: buildRealList(),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: .fromLTRB(
                                padding.left,
                                0.0,
                                padding.right,
                                0.0,
                              ),
                              child: _PaginationFooter(
                                isLoadingMore: appsState.isLoadingMore,
                                hasError: appsState.paginationError != null,
                                errorMessage:
                                    appsState.paginationError?.message,
                                hasMore: appsState.hasMore,
                                onLoadMore: () => context.read<AppsBloc>().add(
                                  const AppsNextPageRequested(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class const _CategoryFilterChip({
  required final String label,
  required final bool selected,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return SizedTouchTarget(
      minimumSize: const .square(48.0),
      child: FilledButton(
        style: LegacyThemeFactory.createButtonStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
          stateTheme: stateTheme,
          typescaleTheme: typescaleTheme,
          size: .extraSmall,
          shape: .round,
          color: selected ? .tonal : .outlined,
          isSelected: selected,
          selectedShape: .round,
          selectedContainerColor: colorTheme.secondaryContainer,
          selectedContentColor: colorTheme.onSecondaryContainer,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2b. App Search View (mirrors AppSearchBloc: recent queries, debounce,
//     pagination, loading/error/retry, expanded AppBarWithSearch visuals)
// ---------------------------------------------------------------------------

class AppSearchScreen extends StatelessWidget {
  const new({super.key, this.category, this.backendCategory});

  final PrototypeCategory? category;
  final AppCategory? backendCategory;

  @override
  Widget build(BuildContext context) =>
      switch (_PrototypeConfigScope.of(context).dataSource) {
        .poc => _PocAppSearchScreen(category: category),
        .backend => _BackendAppSearchScreen(category: backendCategory),
      };
}

class const _SearchBarHeader({
  required final TextEditingController controller,
  required final String hintText,
  required final bool showClearButton,
  required final ValueChanged<String> onChanged,
  required final ValueChanged<String> onSubmitted,
  required final VoidCallback onClear,
  required final Widget trailingMenu,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = DefaultTextStyle.of(context).style;
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    const searchBarHeight = 56.0;
    final inputTextStyle = defaultTextStyle.merge(
      typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
    );
    final inputTextLineHeight =
        (inputTextStyle.fontSize ?? 0.0) * (inputTextStyle.height ?? 0.0);
    final inputVerticalPadding = clampDouble(
      (searchBarHeight - inputTextLineHeight) / 2.0,
      0.0,
      searchBarHeight,
    );

    return Padding(
      padding: .fromLTRB(
        padding.left + 12.0,
        padding.top + 4.0,
        padding.right + 12.0,
        4.0,
      ),
      child: SearchBarContainer(
        height: searchBarHeight,
        color: colorTheme.surfaceContainerHigh,
        child: Flex.horizontal(
          children: [
            Padding(
              padding: const .symmetric(horizontal: 8.0),
              child: SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .standard,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Back",
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(MaterialSymbols.chevron_backward_rounded),
                ),
              ),
            ),
            Flexible.tight(
              child: TextField(
                controller: controller,
                autofocus: true,
                clipBehavior: .hardEdge,
                maxLines: 1,
                style: inputTextStyle,
                textAlign: .start,
                textAlignVertical: .center,
                textInputAction: .search,
                textCapitalization: .none,
                keyboardType: .text,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                decoration: InputDecoration(
                  border: .none,
                  hintText: hintText,
                  hintStyle: typescaleTheme.bodyLarge.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: .infinity,
                    maxWidth: .infinity,
                    minHeight: searchBarHeight,
                    maxHeight: searchBarHeight,
                  ),
                  contentPadding: .symmetric(vertical: inputVerticalPadding),
                ),
              ),
            ),
            Padding(
              padding: const .symmetric(horizontal: 8.0),
              child: Flex.horizontal(
                mainAxisSize: .min,
                spacing: 8.0,
                children: [
                  if (showClearButton)
                    SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          color: .standard,
                          tapTargetSize: .shrinkWrap,
                        ),
                        tooltip: "Clear search",
                        onPressed: onClear,
                        icon: const Icon(MaterialSymbols.clear_rounded),
                      ),
                    ),
                  trailingMenu,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _SearchPromptEmptyView({required final String message})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Align.center(
      child: Padding(
        padding: const .all(24.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .center,
          spacing: 12.0,
          children: [
            SearchSparkIcon(
              opticalSize: 32.0,
              size: 32.0,
              color: colorTheme.onSurfaceVariant,
            ),
            Text(
              message,
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}

class const _RecentSearchesView({
  required final List<String> recentQueries,
  required final ValueChanged<String> onSelectQuery,
  required final ValueChanged<String> onRemoveQuery,
  required final VoidCallback onClearAll,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: .fromLTRB(
              padding.left + 24.0,
              8.0,
              padding.right + 16.0,
              4.0,
            ),
            child: Flex.horizontal(
              spacing: 8.0,
              children: [
                Flexible.tight(
                  child: Text(
                    "Recent searches",
                    style: typescaleTheme.titleSmall.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                  ),
                ),
                SizedTouchTarget(
                  minimumSize: const .square(48.0),
                  child: TextButton(
                    style: LegacyThemeFactory.createButtonStyle(
                      colorTheme: colorTheme,
                      elevationTheme: elevationTheme,
                      shapeTheme: shapeTheme,
                      stateTheme: stateTheme,
                      typescaleTheme: typescaleTheme,
                      size: .extraSmall,
                      color: .text,
                      tapTargetSize: .shrinkWrap,
                    ),
                    onPressed: onClearAll,
                    child: const Text("Clear all"),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: .fromLTRB(padding.left + 8.0, 0.0, padding.right + 8.0, 0.0),
          sliver: SliverList.separated(
            itemCount: recentQueries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 2.0),
            itemBuilder: (context, index) {
              final recentQuery = recentQueries[index];
              return ListItemContainer(
                isFirst: index == 0,
                isLast: index == recentQueries.length - 1,
                containerColor: const .all(Colors.transparent),
                child: ListItemInteraction(
                  onTap: () => onSelectQuery(recentQuery),
                  child: ListItemLayout(
                    leading: SizedBox.square(
                      dimension: 32.0,
                      child: Surface(
                        shape: shapeTheme.applyCorner(
                          corner: shapeTheme.cornerFull,
                        ),
                        color: colorTheme.surfaceContainerHigh,
                        child: const Icon(
                          MaterialSymbols.history_rounded,
                          opticalSize: 20.0,
                          size: 20.0,
                        ),
                      ),
                    ),
                    label: Text(recentQuery, maxLines: 1, overflow: .ellipsis),
                    trailing: SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          color: .standard,
                          size: .extraSmall,
                          tapTargetSize: .shrinkWrap,
                        ),
                        tooltip: "Remove recent search",
                        onPressed: () => onRemoveQuery(recentQuery),
                        icon: const Icon(MaterialSymbols.close_rounded),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 8.0 + padding.bottom)),
      ],
    );
  }
}

class const _SearchSkeletonView() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final placeholders = _skeletonAppPlaceholders.take(4).toList();
    return CustomScrollView(
      slivers: [
        SliverSkeletonizer(
          enabled: true,
          child: SliverPadding(
            padding: .fromLTRB(
              padding.left + 8.0,
              4.0,
              padding.right + 8.0,
              0.0,
            ),
            sliver: SliverList.separated(
              itemCount: placeholders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (context, index) => _AppListItem(
                app: placeholders[index],
                installState: const _InstallViewNotInstalled(),
                installActions: _InstallActions.empty,
                isFirst: index == 0,
                isLast: index == placeholders.length - 1,
                onTap: () {},
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 8.0 + padding.bottom)),
      ],
    );
  }
}

class _PocAppSearchScreen extends StatefulWidget {
  const new({this.category});

  final PrototypeCategory? category;

  @override
  State<_PocAppSearchScreen> createState() => _PocAppSearchScreenState();
}

class _PocAppSearchScreenState extends State<_PocAppSearchScreen> {
  static const _pageSize = 5;
  static const _maximumRecentQueries = 10;

  final _searchController = TextEditingController();
  String _inputText = "";
  String _committedQuery = "";
  late List<String> _recentQueries;
  _ScreenState _screenState = .content;
  bool _isSearching = false;
  int _loadedCount = _pageSize;
  bool _isLoadingMore = false;
  Timer? _debounceTimer;
  Timer? _paginationTimer;

  @override
  void initState() {
    super.initState();
    _recentQueries = switch (widget.category) {
      final category? =>
        _apps
            .where((app) => app.categoryId == category.id)
            .map((app) => app.name)
            .take(2)
            .toList(),
      null => ["ITMO", "Finance", "Maps"],
    };
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<PrototypeAppItem> get _scopedApps => switch (widget.category) {
    final category? =>
      _apps.where((app) => app.categoryId == category.id).toList(),
    null => _apps,
  };

  List<PrototypeAppItem> get _allResults {
    final q = _committedQuery.trim().toLowerCase();
    if (q.isEmpty || _screenState == .empty) return const [];
    return _scopedApps.where((app) {
      final category = _categoryById(app.categoryId);
      return app.name.toLowerCase().contains(q) ||
          app.developer.toLowerCase().contains(q) ||
          app.packageName.toLowerCase().contains(q) ||
          app.shortDescription.toLowerCase().contains(q) ||
          app.fullDescription.toLowerCase().contains(q) ||
          category.name.toLowerCase().contains(q);
    }).toList();
  }

  List<PrototypeAppItem> get _pagedResults =>
      _allResults.take(_loadedCount).toList();

  bool get _hasMore => _loadedCount < _allResults.length;

  void _recordRecentQuery(String query) {
    final normalized = query.toLowerCase();
    final updated = <String>[
      query,
      for (final item in _recentQueries)
        if (item.toLowerCase() != normalized) item,
    ];
    _recentQueries = updated.length > _maximumRecentQueries
        ? updated.sublist(0, _maximumRecentQueries)
        : updated;
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _inputText = value;
        _committedQuery = "";
        _isSearching = false;
        _isLoadingMore = false;
        _loadedCount = _pageSize;
        if (_screenState == .paginationError) {
          _screenState = .content;
        }
      });
      return;
    }

    setState(() {
      _inputText = value;
      _isSearching = true;
      _isLoadingMore = false;
    });
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _committedQuery = trimmed;
        _loadedCount = _pageSize;
        _isSearching = false;
      });
    });
  }

  void _submitQuery(String value) {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _clearQuery();
      return;
    }
    _searchController
      ..text = trimmed
      ..selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() {
      _inputText = trimmed;
      _committedQuery = trimmed;
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .error || _screenState == .paginationError) {
        _screenState = .content;
      }
      _recordRecentQuery(trimmed);
    });
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _paginationTimer?.cancel();
    _searchController.clear();
    setState(() {
      _inputText = "";
      _committedQuery = "";
      _loadedCount = _pageSize;
      _isSearching = false;
      _isLoadingMore = false;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
  }

  void _removeRecentQuery(String query) {
    setState(() {
      _recentQueries = [
        for (final item in _recentQueries)
          if (item != query) item,
      ];
    });
  }

  void _clearRecentQueries() {
    setState(() => _recentQueries = const []);
  }

  void _loadNextPage() {
    if (_isLoadingMore || !_hasMore) return;
    _paginationTimer?.cancel();
    setState(() {
      _isLoadingMore = true;
      if (_screenState == .paginationError) {
        _screenState = .content;
      }
    });
    _paginationTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _loadedCount = (_loadedCount + _pageSize).clamp(0, _allResults.length);
        _isLoadingMore = false;
      });
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (_screenState == .content &&
        !_isSearching &&
        !_isLoadingMore &&
        _hasMore &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      _loadNextPage();
    }
    return false;
  }

  void _openAppDetail(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final trimmedQuery = _committedQuery.trim();
    final hasQuery = _inputText.trim().isNotEmpty;
    final allResults = _allResults;
    final results = _pagedResults;
    final isLoading = _screenState == .loading || _isSearching;

    return Scaffold(
      backgroundColor: colorTheme.surfaceContainerLow,
      body: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          _SearchBarHeader(
            controller: _searchController,
            hintText: switch (widget.category) {
              final category? => "Search in ${category.name}",
              null => "Search apps",
            },
            showClearButton: _inputText.isNotEmpty,
            onChanged: _onQueryChanged,
            onSubmitted: _submitQuery,
            onClear: _clearQuery,
            trailingMenu: _ScreenStateMenu(
              current: _screenState,
              states: const [
                .content,
                .loading,
                .empty,
                .paginationError,
                .error,
              ],
              extraActions: [_switchDataSourceMenuAction(context)],
              onChanged: (state) {
                _debounceTimer?.cancel();
                _paginationTimer?.cancel();
                setState(() {
                  _screenState = state;
                  _isSearching = false;
                  _isLoadingMore = false;
                  if (state == .paginationError) {
                    _loadedCount = _pageSize;
                  }
                });
              },
            ),
          ),
          Flexible.tight(
            child: switch (_screenState) {
              .error => _ErrorStateView(
                onRetry: () {
                  setState(() => _screenState = .content);
                  if (trimmedQuery.isNotEmpty) {
                    _submitQuery(trimmedQuery);
                  }
                },
              ),
              _ when isLoading => const _SearchSkeletonView(),
              _ when !hasQuery =>
                _recentQueries.isEmpty || _screenState == .empty
                    ? _SearchPromptEmptyView(
                        message: switch (widget.category) {
                          final category? =>
                            "Search in ${category.name} by name, "
                                "developer, or description.",
                          null =>
                            "Search apps by name, developer, or description.",
                        },
                      )
                    : _RecentSearchesView(
                        recentQueries: _recentQueries,
                        onSelectQuery: _submitQuery,
                        onRemoveQuery: _removeRecentQuery,
                        onClearAll: _clearRecentQueries,
                      ),
              _ when results.isEmpty => _SearchPromptEmptyView(
                message: 'No apps found for "$trimmedQuery".',
              ),
              _ => NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: .fromLTRB(
                          padding.left + 16.0,
                          8.0,
                          padding.right + 16.0,
                          8.0,
                        ),
                        child: Text(
                          allResults.length == 1
                              ? "1 result"
                              : "${allResults.length} results",
                          style: typescaleTheme.titleSmall.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        0.0,
                        padding.right + 8.0,
                        0.0,
                      ),
                      sliver: SliverList.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
                        itemBuilder: (context, index) {
                          final app = results[index];
                          return _PocAppListItem(
                            key: ValueKey(app.id),
                            app: app,
                            isFirst: index == 0,
                            isLast: index == results.length - 1,
                            onTap: () => _openAppDetail(app),
                          );
                        },
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: .fromLTRB(
                          padding.left,
                          0.0,
                          padding.right,
                          8.0 + padding.bottom,
                        ),
                        child: _PaginationFooter(
                          isLoadingMore: _isLoadingMore,
                          hasError: _screenState == .paginationError,
                          hasMore: _hasMore,
                          onLoadMore: _loadNextPage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class const _BackendAppSearchScreen({final AppCategory? category})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppSearchBloc>(
    create: (context) => AppSearchBloc(
      appRepository: context.read<AppRepository>(),
      categorySlug: category?.slug,
    ),
    child: _BackendAppSearchView(category: category),
  );
}

class _BackendAppSearchView extends StatefulWidget {
  const new({this.category});

  final AppCategory? category;

  @override
  State<_BackendAppSearchView> createState() => _BackendAppSearchViewState();
}

class _BackendAppSearchViewState extends State<_BackendAppSearchView> {
  final _searchController = TextEditingController();
  String _inputText = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _inputText = value);
    final bloc = context.read<AppSearchBloc>();
    if (value.trim().isEmpty) {
      bloc.add(const AppSearchCleared());
    } else {
      bloc.add(AppSearchQueryChanged(query: value));
    }
  }

  void _submitQuery(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _clearQuery();
      return;
    }
    _searchController
      ..text = trimmed
      ..selection = TextSelection.collapsed(offset: trimmed.length);
    setState(() => _inputText = trimmed);
    context.read<AppSearchBloc>().add(AppSearchSubmitted(query: trimmed));
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _inputText = "");
    context.read<AppSearchBloc>().add(const AppSearchCleared());
  }

  bool _onScrollNotification(
    ScrollNotification notification,
    AppSearchState state,
  ) {
    if (state.status == .success &&
        !state.isLoadingMore &&
        state.hasMore &&
        state.paginationError == null &&
        notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 160.0) {
      context.read<AppSearchBloc>().add(const AppSearchNextPageRequested());
    }
    return false;
  }

  void _openAppDetail(AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AppDetailScreen(backendApp: app)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final searchState = context.watch<AppSearchBloc>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;

    return BlocListener<AppSearchBloc, AppSearchState>(
      listenWhen: (previous, current) =>
          previous.results != current.results && current.results.isNotEmpty,
      listener: (context, state) {
        context.read<AppInstallBloc>().add(
          AppInstallPackagesSynced(
            packageNames: [for (final app in state.results) app.packageName],
          ),
        );
      },
      child: Scaffold(
        backgroundColor: colorTheme.surfaceContainerLow,
        body: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            _SearchBarHeader(
              controller: _searchController,
              hintText: switch (widget.category) {
                final category? => "Search in ${category.name}",
                null => "Search apps",
              },
              showClearButton: _inputText.isNotEmpty,
              onChanged: _onQueryChanged,
              onSubmitted: _submitQuery,
              onClear: _clearQuery,
              trailingMenu: _ActionMenu(
                actions: [
                  _serverUrlMenuAction(context),
                  _switchDataSourceMenuAction(context),
                ],
              ),
            ),
            Flexible.tight(
              child: switch (searchState.status) {
                .failure => _ErrorStateView(
                  message: searchState.error?.message,
                  onRetry: () => context.read<AppSearchBloc>().add(
                    const AppSearchRetried(),
                  ),
                ),
                .loading => const _SearchSkeletonView(),
                .initial =>
                  searchState.recentQueries.isEmpty
                      ? _SearchPromptEmptyView(
                          message: switch (widget.category) {
                            final category? =>
                              "Search in ${category.name} by name, "
                                  "developer, or description.",
                            null =>
                              "Search apps by name, developer, or description.",
                          },
                        )
                      : _RecentSearchesView(
                          recentQueries: searchState.recentQueries,
                          onSelectQuery: _submitQuery,
                          onRemoveQuery: (query) => context
                              .read<AppSearchBloc>()
                              .add(AppSearchRecentQueryRemoved(query: query)),
                          onClearAll: () => context.read<AppSearchBloc>().add(
                            const AppSearchRecentQueriesCleared(),
                          ),
                        ),
                .success when searchState.isEmpty => _SearchPromptEmptyView(
                  message: 'No apps found for "${searchState.query}".',
                ),
                .success => NotificationListener<ScrollNotification>(
                  onNotification: (notification) =>
                      _onScrollNotification(notification, searchState),
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: .fromLTRB(
                            padding.left + 16.0,
                            8.0,
                            padding.right + 16.0,
                            8.0,
                          ),
                          child: Text(
                            searchState.totalCount == 1
                                ? "1 result"
                                : "${searchState.totalCount} results",
                            style: typescaleTheme.titleSmall.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: .fromLTRB(
                          padding.left + 8.0,
                          0.0,
                          padding.right + 8.0,
                          0.0,
                        ),
                        sliver: SliverList.separated(
                          itemCount: searchState.results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 2.0),
                          itemBuilder: (context, index) {
                            final app = searchState.results[index];
                            final categoryName =
                                categoriesState
                                    .categoryById(app.categoryId)
                                    ?.name ??
                                widget.category?.name ??
                                "";
                            return _BackendAppListItem(
                              key: ValueKey(app.id),
                              app: app,
                              categoryName: categoryName,
                              isFirst: index == 0,
                              isLast: index == searchState.results.length - 1,
                              onTap: () => _openAppDetail(app),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: .fromLTRB(
                            padding.left,
                            0.0,
                            padding.right,
                            8.0 + padding.bottom,
                          ),
                          child: _PaginationFooter(
                            isLoadingMore: searchState.isLoadingMore,
                            hasError: searchState.paginationError != null,
                            errorMessage: searchState.paginationError?.message,
                            hasMore: searchState.hasMore,
                            onLoadMore: () => context.read<AppSearchBloc>().add(
                              const AppSearchNextPageRequested(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class const _PocAppListItem({
  super.key,
  required final PrototypeAppItem app,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = _InstallStoreScope.of(context);
    return _AppListItem(
      app: _AppViewData.fromPoc(app),
      installState: _mapPocInstallState(app, store),
      installActions: _mapPocInstallActions(app, store),
      isFirst: isFirst,
      isLast: isLast,
      onTap: onTap,
    );
  }
}

class const _BackendAppListItem({
  super.key,
  required final AppInfo app,
  required final String categoryName,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final status = context.select<AppInstallBloc, AppInstallStatus>(
      (bloc) => bloc.state.statusOf(app.packageName),
    );
    final coordinator = _BackendInstallCoordinatorScope.of(context);
    final iconUri = context.read<AppRepository>().getIconUri(app.id);
    return _AppListItem(
      app: _AppViewData.fromBackend(
        app,
        categoryName: categoryName,
        iconUri: iconUri,
      ),
      installState: _mapBackendInstallState(app, status, coordinator),
      installActions: _mapBackendInstallActions(app, coordinator),
      isFirst: isFirst,
      isLast: isLast,
      onTap: onTap,
    );
  }
}

class const _AppListItem({
  required final _AppViewData app,
  required final _InstallViewState installState,
  required final _InstallActions installActions,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final (subtitleText, subtitleColor) = switch (installState) {
      _InstallViewPending(:final isUpdate) => (
        isUpdate ? "Waiting to update..." : "Pending...",
        colorTheme.primary,
      ),
      _InstallViewDownloading(:final progress, :final isUpdate) => (
        progress != null
            ? "${isUpdate ? "Updating" : "Downloading"} · ${(progress * 100).round()}%"
            : (isUpdate ? "Updating..." : "Downloading..."),
        colorTheme.primary,
      ),
      _InstallViewInstalling(:final isUpdate) => (
        isUpdate ? "Updating..." : "Installing...",
        colorTheme.primary,
      ),
      _InstallViewUninstalling() => (
        "Uninstalling...",
        colorTheme.onSurfaceVariant,
      ),
      _InstallViewFailed() => ("Installation failed", colorTheme.error),
      _ => (app.shortDescription, colorTheme.onSurfaceVariant),
    };

    final metaLabel = app.categoryName.isNotEmpty
        ? "${app.categoryName} · ${app.ageRatingLabel}"
        : app.ageRatingLabel;

    return ListItemContainer(
      isFirst: isFirst,
      isLast: isLast,
      child: ListItemInteraction(
        onTap: onTap,
        child: ListItemLayout(
          leading: _AppIconTile(spec: app.icon, size: 56.0),
          label: Flex.vertical(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              Flex.horizontal(
                spacing: 8.0,
                crossAxisAlignment: .center,
                children: [
                  Flexible.loose(
                    child: Text(
                      app.name,
                      style: typescaleTheme.bodyLargeEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: .ellipsis,
                    ),
                  ),
                  Text(
                    metaLabel,
                    style: typescaleTheme.bodySmall.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                ],
              ),
              const SizedBox(height: 2.0),
              Text(
                subtitleText,
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: subtitleColor,
                ),
                maxLines: 2,
                overflow: .ellipsis,
              ),
            ],
          ),
          trailing: Skeleton.ignore(
            child: switch (installState) {
              _InstallViewPending() ||
              _InstallViewDownloading() ||
              _InstallViewInstalling() ||
              _InstallViewUninstalling() => const _ListItemLoadingIndicator(
                size: 24.0,
              ),
              _InstallViewInstalled(hasUpdate: true) => SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .small,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: installActions.onInstall,
                  child: const Text("Update"),
                ),
              ),
              _InstallViewInstalled() => SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    // typescaleTheme: typescaleTheme,
                    size: .small,
                    color: .filled,
                    width: .narrow,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: installActions.onOpen,
                  icon: const Icon(MaterialSymbols.open_in_new_rounded),
                ),
              ),
              _ => const Icon(MaterialSymbols.chevron_forward_rounded),
            },
          ),
        ),
      ),
    );
  }
}

class const _ListItemLoadingIndicator({
  super.key,
  final double? size,
  final Color? color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = this.size ?? iconTheme.size;
    final color = this.color ?? iconTheme.color;
    return SizedBox.square(
      dimension: size,
      child: OverflowBox(
        maxWidth: size,
        maxHeight: size,
        child: SizedBox.square(
          dimension: _activeIndicatorScale * size,
          child: LoadingIndicatorTheme.mergeWithData(
            data: .from(activeIndicatorColor: .all(color)),
            child: const LoadingIndicator(
              progress: null,
              containment: .uncontained,
            ),
          ),
        ),
      ),
    );
  }

  static const _activeIndicatorScale = 48.0 / 38.0;
}

class const _AppMetricBadge({required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: SizedBox(
        height: 24.0,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
          color: colorTheme.surfaceContainerLow,
          child: Padding(
            padding: const .symmetric(horizontal: 8.0),
            child: Align.center(
              widthFactor: 1.0,
              child: DefaultTextStyle.merge(
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                child: IconTheme.mergeWithData(
                  data: .from(
                    color: colorTheme.onSurfaceVariant,
                    size: 16.0,
                    opticalSize: 16.0,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Categories Screen
// ---------------------------------------------------------------------------

class const CategoriesScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      switch (_PrototypeConfigScope.of(context).dataSource) {
        .poc => const _PocCategoriesScreen(),
        .backend => const _BackendCategoriesScreen(),
      };
}

class const _CategoryListSliver({
  required final List<_CategoryViewData> categories,
  required final ValueChanged<_CategoryViewData> onCategoryTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    return SliverPadding(
      padding: .fromLTRB(
        padding.left + 8.0,
        4.0,
        padding.right + 8.0,
        padding.bottom + 16.0,
      ),
      sliver: SliverList.separated(
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(height: 2.0),
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = category.appsCount;
          return ListItemContainer(
            isFirst: index == 0,
            isLast: index == categories.length - 1,
            child: ListItemInteraction(
              onTap: () => onCategoryTap(category),
              child: ListItemLayout(
                leading: Skeleton.unite(
                  child: SizedBox.square(
                    dimension: 40.0,
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerFull,
                      ),
                      color: colorTheme.secondaryContainer,
                      child: Align.center(
                        child: Icon(
                          _categoryIconForSlug(category.slug),
                          size: 20.0,
                          opticalSize: 20.0,
                          color: colorTheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
                label: Text(category.name),
                supporting: Text(count == 1 ? "1 app" : "$count apps"),
                trailing: const Skeleton.ignore(
                  child: Icon(MaterialSymbols.chevron_right_rounded),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PocCategoriesScreen extends StatefulWidget {
  const new();

  @override
  State<_PocCategoriesScreen> createState() => _PocCategoriesScreenState();
}

class _PocCategoriesScreenState extends State<_PocCategoriesScreen> {
  _ScreenState _screenState = .content;

  List<PrototypeCategory> get _visibleCategories =>
      _screenState == .empty ? const [] : _categories;

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  void _openCategory(PrototypeCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoreScreen(category: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final categories = _visibleCategories;

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Categories",
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .empty, .error],
                    extraActions: [_switchDataSourceMenuAction(context)],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading || .empty || .paginationError => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final isLoading =
                        _screenState == .loading || controller.isRefreshing;
                    if (!isLoading && categories.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align.center(
                          child: Text(
                            "No categories available.",
                            style: typescaleTheme.bodyLarge.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    final display = isLoading ? _categories : categories;
                    return SliverSkeletonizer(
                      enabled: isLoading,
                      child: _CategoryListSliver(
                        categories: [
                          for (final c in display) _CategoryViewData.fromPoc(c),
                        ],
                        onCategoryTap: (viewData) =>
                            _openCategory(_categoryById(viewData.id)),
                      ),
                    );
                  },
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class _BackendCategoriesScreen extends StatefulWidget {
  const new();

  @override
  State<_BackendCategoriesScreen> createState() =>
      _BackendCategoriesScreenState();
}

class _BackendCategoriesScreenState extends State<_BackendCategoriesScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CategoriesCubit>();
    if (cubit.state.status == .initial) {
      unawaited(cubit.load());
    }
  }

  Future<void> _onRefresh() => context.read<CategoriesCubit>().refresh();

  void _openCategory(AppCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreScreen(backendCategory: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final state = context.watch<CategoriesCubit>().state;
    final isInitialLoading = state.status == .initial || state.isLoading;
    final isHardFailure = state.status == .failure && state.categories.isEmpty;

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  "Categories",
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ActionMenu(
                    actions: [
                      _serverUrlMenuAction(context),
                      _switchDataSourceMenuAction(context),
                    ],
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            if (isHardFailure)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _ErrorStateView(
                  message: state.error?.message,
                  onRetry: () =>
                      unawaited(context.read<CategoriesCubit>().refresh()),
                ),
              )
            else ...[
              if (state.status == .failure && state.categories.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: .fromLTRB(
                      padding.left + 8.0,
                      4.0,
                      padding.right + 8.0,
                      4.0,
                    ),
                    child: _InlineErrorBanner(
                      message:
                          state.error?.message ??
                          "Couldn't refresh categories.",
                      onRetry: () =>
                          unawaited(context.read<CategoriesCubit>().refresh()),
                    ),
                  ),
                ),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final showSkeleton =
                      isInitialLoading ||
                      state.isRefreshing ||
                      controller.isRefreshing;
                  if (!showSkeleton && state.categories.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Align.center(
                        child: Text(
                          "No categories available.",
                          style: typescaleTheme.bodyLarge.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  if (isInitialLoading && state.categories.isEmpty) {
                    return SliverSkeletonizer(
                      enabled: true,
                      child: _CategoryListSliver(
                        categories: _skeletonCategoryPlaceholders,
                        onCategoryTap: (_) {},
                      ),
                    );
                  }
                  final byId = {for (final c in state.categories) c.id: c};
                  return SliverSkeletonizer(
                    enabled: showSkeleton,
                    child: _CategoryListSliver(
                      categories: [
                        for (final c in state.categories)
                          _CategoryViewData.fromBackend(c),
                      ],
                      onCategoryTap: (viewData) {
                        if (byId[viewData.id] case final category?) {
                          _openCategory(category);
                        }
                      },
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. App Detail Screen (mirrors AppDetailBloc + AppBuild + AppInstallBloc)
// ---------------------------------------------------------------------------

class AppDetailScreen extends StatelessWidget {
  const new({super.key, this.app, this.backendApp, this.backendAppId})
    : assert(
        app != null || backendApp != null || backendAppId != null,
        "Either app, backendApp, or backendAppId must be provided.",
      );

  final PrototypeAppItem? app;
  final AppInfo? backendApp;
  final String? backendAppId;

  @override
  Widget build(BuildContext context) =>
      switch (_PrototypeConfigScope.of(context).dataSource) {
        .poc => _PocAppDetailScreen(app: app ?? _apps.first),
        .backend => _BackendAppDetailScreen(
          appId: backendApp?.id ?? backendAppId!,
          initialApp: backendApp,
        ),
      };
}

class const _AppDetailContentSliver({
  required final _AppViewData app,
  required final _InstallViewState installState,
  required final _InstallActions installActions,
  required final List<PrototypeScreenshot> screenshots,
  required final List<_AppBuildViewData> latestBuilds,
  required final _AppBuildViewData? activeBuild,
  required final _AppBuildViewData? recommendedBuild,
  required final bool isMetadataLoading,
  required final ValueChanged<_AppBuildViewData> onSelectBuild,
  required final ValueChanged<int> onOpenScreenshot,
  required final List<Widget> similarAppCards,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final activeBuild = this.activeBuild;

    return SliverList.list(
      children: [
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            4.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                spacing: 16.0,
                children: [
                  Flex.horizontal(
                    crossAxisAlignment: .start,
                    spacing: 16.0,
                    children: [
                      _AppIconTile(spec: app.icon, size: 76.0),
                      Flexible.tight(
                        child: Flex.vertical(
                          crossAxisAlignment: .start,
                          spacing: 4.0,
                          children: [
                            Text(
                              app.name,
                              style: typescaleTheme.headlineSmallEmphasized
                                  .toTextStyle(color: colorTheme.onSurface),
                            ),
                            Text(
                              app.developer,
                              style: typescaleTheme.titleSmall.toTextStyle(
                                color: colorTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 6.0,
                              children: [
                                if (app.categoryName.isNotEmpty)
                                  _MetaBadge(label: app.categoryName),
                                _MetaBadge(label: app.ageRatingLabel),
                                if (activeBuild != null) ...[
                                  _MetaBadge(
                                    label: "v${activeBuild.versionName}",
                                  ),
                                  _MetaBadge(
                                    label: _formatBytes(
                                      activeBuild.sizeInBytes,
                                    ),
                                  ),
                                  _MetaBadge(label: activeBuild.architecture),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Skeleton.unite(
                    child: _InstallActionButton(
                      state: installState,
                      actions: installActions,
                      compact: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (screenshots.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Screenshots",
                style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                  color: colorTheme.onSurface,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 220.0,
            child: ListView.separated(
              scrollDirection: .horizontal,
              padding: .fromLTRB(
                padding.left + 8.0,
                0.0,
                padding.right + 8.0,
                0.0,
              ),
              itemCount: screenshots.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) => _ScreenshotPreviewCard(
                screenshot: screenshots[index],
                onTap: () => onOpenScreenshot(index),
              ),
            ),
          ),
          const SizedBox(height: 16.0),
        ],
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            0.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .start,
                spacing: 8.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "About this app",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    app.shortDescription,
                    style: typescaleTheme.bodyLarge.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                  ),
                  Text(
                    app.fullDescription,
                    style: typescaleTheme.bodyMedium.toTextStyle(
                      color: colorTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: .fromLTRB(
            padding.left + 8.0,
            0.0,
            padding.right + 8.0,
            16.0,
          ),
          child: Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
            color: colorTheme.surface,
            child: Padding(
              padding: const .all(16.0),
              child: Flex.vertical(
                crossAxisAlignment: .start,
                spacing: 10.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "App info & builds",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  _DetailInfoRow(label: "Package", value: app.packageName),
                  if (app.categoryName.isNotEmpty)
                    _DetailInfoRow(label: "Category", value: app.categoryName),
                  _DetailInfoRow(
                    label: "Age rating",
                    value: app.ageRatingLabel,
                  ),
                  if (activeBuild != null) ...[
                    _DetailInfoRow(
                      label: "Version",
                      value:
                          "${activeBuild.versionName} (${activeBuild.versionCode})",
                    ),
                    _DetailInfoRow(
                      label: "Architecture",
                      value: activeBuild.architecture,
                    ),
                    _DetailInfoRow(
                      label: "APK file",
                      value: activeBuild.fileName,
                    ),
                    _DetailInfoRow(
                      label: "Download size",
                      value: _formatBytes(activeBuild.sizeInBytes),
                    ),
                    _DetailInfoRow(
                      label: "Released",
                      value: _formatReleaseDate(activeBuild.createdAt),
                    ),
                  ] else if (!isMetadataLoading)
                    Text(
                      "No compatible APK builds available for this device.",
                      style: typescaleTheme.bodyMedium.toTextStyle(
                        color: colorTheme.error,
                      ),
                    ),
                  if (latestBuilds.length > 1 ||
                      (activeBuild == null && latestBuilds.isNotEmpty)) ...[
                    const SizedBox(height: 4.0),
                    Skeleton.keep(
                      child: Text(
                        "Available architectures",
                        style: typescaleTheme.labelLarge.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        for (final build in latestBuilds)
                          SizedTouchTarget(
                            minimumSize: const .square(48.0),
                            child: FilledButton(
                              style: LegacyThemeFactory.createButtonStyle(
                                colorTheme: colorTheme,
                                elevationTheme: elevationTheme,
                                shapeTheme: shapeTheme,
                                stateTheme: stateTheme,
                                typescaleTheme: typescaleTheme,
                                size: .extraSmall,
                                shape: .round,
                                color: build.id == activeBuild?.id
                                    ? .tonal
                                    : .outlined,
                                isSelected: build.id == activeBuild?.id,
                                selectedShape: .round,
                                selectedContainerColor:
                                    colorTheme.secondaryContainer,
                                selectedContentColor:
                                    colorTheme.onSecondaryContainer,
                                tapTargetSize: .shrinkWrap,
                              ),
                              onPressed: () => onSelectBuild(build),
                              child: Text(
                                build.id == recommendedBuild?.id
                                    ? "${build.architecture} (Recommended)"
                                    : build.architecture,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (similarAppCards.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Similar apps",
                style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                  color: colorTheme.onSurface,
                ),
              ),
            ),
          ),
          Padding(
            padding: .only(bottom: padding.bottom + 24.0),
            child: SizedBox(
              height: 196.0,
              child: ListView.separated(
                scrollDirection: .horizontal,
                padding: .fromLTRB(
                  padding.left + 8.0,
                  0.0,
                  padding.right + 8.0,
                  0.0,
                ),
                itemCount: similarAppCards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8.0),
                itemBuilder: (_, index) => similarAppCards[index],
              ),
            ),
          ),
        ] else
          SizedBox(height: padding.bottom + 8.0),
      ],
    );
  }
}

class _PocAppDetailScreen extends StatefulWidget {
  const new({required this.app});

  final PrototypeAppItem app;

  @override
  State<_PocAppDetailScreen> createState() => _PocAppDetailScreenState();
}

class _PocAppDetailScreenState extends State<_PocAppDetailScreen> {
  _ScreenState _screenState = .content;
  late final List<PrototypeAppBuild> _latestBuilds;
  late final PrototypeAppBuild? _recommendedBuild;
  PrototypeAppBuild? _selectedBuild;

  @override
  void initState() {
    super.initState();
    _latestBuilds = _latestBuildsForApp(widget.app.id);
    _recommendedBuild = _selectRecommendedBuild(_latestBuilds);
    _selectedBuild = _recommendedBuild;
  }

  Future<void> _onRefresh() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _screenState = .content);
    }
  }

  List<PrototypeScreenshot> _screenshotsFor(PrototypeAppItem app) => [
    for (var i = 0; i < app.screenshotCount; i++)
      PocPrototypeScreenshot(
        index: i,
        appName: app.name,
        color: app.color,
        icon: app.icon,
      ),
  ];

  void _openScreenshots(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenScreenshotsScreen(
          screenshots: _screenshotsFor(widget.app),
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _openSimilarApp(PrototypeAppItem app) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => AppDetailScreen(app: app)));
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final store = _InstallStoreScope.of(context);
    final app = widget.app;
    final similarApps = _similarAppsFor(app);
    final activeBuild = _selectedBuild;
    final buildsById = {for (final b in _latestBuilds) b.id: b};

    final Widget detailContent = _AppDetailContentSliver(
      app: _AppViewData.fromPoc(app),
      installState: _mapPocInstallState(app, store, targetBuild: activeBuild),
      installActions: _mapPocInstallActions(
        app,
        store,
        targetBuild: activeBuild,
      ),
      screenshots: _screenshotsFor(app),
      latestBuilds: [
        for (final b in _latestBuilds) _AppBuildViewData.fromPoc(b),
      ],
      activeBuild: activeBuild != null
          ? _AppBuildViewData.fromPoc(activeBuild)
          : null,
      recommendedBuild: _recommendedBuild != null
          ? _AppBuildViewData.fromPoc(_recommendedBuild)
          : null,
      isMetadataLoading: false,
      onSelectBuild: (selected) {
        if (buildsById[selected.id] case final match?) {
          setState(() => _selectedBuild = match);
        }
      },
      onOpenScreenshot: _openScreenshots,
      similarAppCards: [
        for (final similar in similarApps)
          _PocSimilarAppCard(
            app: similar,
            onTap: () => _openSimilarApp(similar),
          ),
      ],
    );

    return Scaffold(
      body: DefaultPullToRefresh(
        onRefresh: _onRefresh,
        builder: (context, controller) => CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(
            parent: controller.createScrollPhysics(),
          ),
          slivers: [
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _PrototypeAppBar(
                leading: _BackIconButton(
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  app.name,
                  style: typescaleTheme.titleLarge.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                actions: [
                  _ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .error],
                    extraActions: [
                      (
                        label: "Simulate update available",
                        icon: MaterialSymbols.system_update_rounded,
                        onPressed: () =>
                            _InstallStoreScope.of(context)
                                .simulateUpdateAvailable(app),
                      ),
                      (
                        label: "Simulate install failure",
                        icon: MaterialSymbols.warning_rounded,
                        onPressed: () => _InstallStoreScope.of(context)
                            .simulateFailure(
                              app.packageName,
                              "Installation failed: network connection interrupted.",
                            ),
                      ),
                      _switchDataSourceMenuAction(context),
                    ],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: _buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    onRetry: () => setState(() => _screenState = .content),
                  ),
                ),
              ],
              .content || .loading || .empty || .paginationError => [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SliverSkeletonizer(
                    enabled:
                        _screenState == .loading || controller.isRefreshing,
                    child: detailContent,
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}

class const _BackendAppDetailScreen({
  required final String appId,
  final AppInfo? initialApp,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppDetailBloc>(
    create: (context) =>
        AppDetailBloc(
          appRepository: context.read<AppRepository>(),
          categoryRepository: context.read<CategoryRepository>(),
          buildRepository: context.read<BuildRepository>(),
        )..add(
          AppDetailStarted(
            appId: appId,
            initialApp: initialApp,
            preferredArchitectures: _preferredDeviceArchitectures,
          ),
        ),
    child: _BackendAppDetailView(appId: appId, initialApp: initialApp),
  );
}

class _BackendAppDetailView extends StatefulWidget {
  const new({required this.appId, this.initialApp});

  final String appId;
  final AppInfo? initialApp;

  @override
  State<_BackendAppDetailView> createState() => _BackendAppDetailViewState();
}

class _BackendAppDetailViewState extends State<_BackendAppDetailView> {
  String? _selectedBuildId;

  Future<void> _onRefresh() async {
    final bloc = context.read<AppDetailBloc>();
    final done = bloc.stream
        .firstWhere((state) => !state.isRefreshing && !state.isLoading)
        .then<void>((_) {}, onError: (_, _) {});
    bloc.add(const AppDetailRefreshed());
    await done;
  }

  void _openScreenshots(List<PrototypeScreenshot> screenshots, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FullscreenScreenshotsScreen(
          screenshots: screenshots,
          initialIndex: index,
        ),
      ),
    );
  }

  void _openSimilarApp(AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AppDetailScreen(backendApp: app)),
    );
  }

  AppBuild? _resolveActiveBuild(AppDetailState state) {
    if (_selectedBuildId case final selectedId?) {
      for (final build in state.latestBuilds) {
        if (build.id == selectedId) return build;
      }
    }
    return state.recommendedBuild;
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final detailState = context.watch<AppDetailBloc>().state;
    final categoriesState = context.watch<CategoriesCubit>().state;
    final coordinator = _BackendInstallCoordinatorScope.of(context);
    final appRepository = context.read<AppRepository>();

    final app = detailState.app;
    final packageName = app?.packageName;
    final installStatus = context.select<AppInstallBloc, AppInstallStatus>(
      (bloc) => packageName != null
          ? bloc.state.statusOf(packageName)
          : const .notInstalled(),
    );

    final isInitialLoading =
        detailState.status == .initial || detailState.isLoading;
    final isHardFailure = detailState.status == .failure && app == null;
    final activeBuild = _resolveActiveBuild(detailState);

    final screenshots = <PrototypeScreenshot>[
      for (var i = 0; i < detailState.screenshotUris.length; i++)
        NetworkPrototypeScreenshot(
          index: i,
          uri: detailState.screenshotUris[i],
        ),
    ];

    Widget buildContentSliver() {
      if (app == null) {
        return _AppDetailContentSliver(
          app: _AppViewData.fromPoc(_apps.first),
          installState: const _InstallViewNotInstalled(),
          installActions: _InstallActions.empty,
          screenshots: const [],
          latestBuilds: const [],
          activeBuild: null,
          recommendedBuild: null,
          isMetadataLoading: true,
          onSelectBuild: (_) {},
          onOpenScreenshot: (_) {},
          similarAppCards: const [],
        );
      }

      final categoryName =
          detailState.category?.name ??
          categoriesState.categoryById(app.categoryId)?.name ??
          "";
      final iconUri = detailState.iconUri ?? appRepository.getIconUri(app.id);
      final hasIcon = isInitialLoading || detailState.hasIcon;

      return _AppDetailContentSliver(
        app: _AppViewData.fromBackend(
          app,
          categoryName: categoryName,
          iconUri: iconUri,
          hasIcon: hasIcon,
        ),
        installState: _mapBackendInstallState(
          app,
          installStatus,
          coordinator,
          targetBuild: activeBuild,
        ),
        installActions: _mapBackendInstallActions(
          app,
          coordinator,
          targetBuild: activeBuild,
          allowInstallWithoutBuild: false,
        ),
        screenshots: screenshots,
        latestBuilds: [
          for (final b in detailState.latestBuilds)
            _AppBuildViewData.fromBackend(b),
        ],
        activeBuild: activeBuild != null
            ? _AppBuildViewData.fromBackend(activeBuild)
            : null,
        recommendedBuild: detailState.recommendedBuild != null
            ? _AppBuildViewData.fromBackend(detailState.recommendedBuild!)
            : null,
        isMetadataLoading: isInitialLoading,
        onSelectBuild: (selected) =>
            setState(() => _selectedBuildId = selected.id),
        onOpenScreenshot: (index) => _openScreenshots(screenshots, index),
        similarAppCards: [
          for (final similar in detailState.similarApps)
            _BackendSimilarAppCard(
              app: similar,
              categoryName:
                  categoriesState.categoryById(similar.categoryId)?.name ??
                  categoryName,
              onTap: () => _openSimilarApp(similar),
            ),
        ],
      );
    }

    return BlocListener<AppDetailBloc, AppDetailState>(
      listenWhen: (previous, current) =>
          previous.status != current.status && current.status == .success,
      listener: (context, state) {
        final packages = <String>[
          if (state.app case final loadedApp?) loadedApp.packageName,
          for (final similar in state.similarApps) similar.packageName,
        ];
        if (packages.isNotEmpty) {
          context.read<AppInstallBloc>().add(
            AppInstallPackagesSynced(packageNames: packages),
          );
        }
      },
      child: Scaffold(
        body: DefaultPullToRefresh(
          onRefresh: _onRefresh,
          builder: (context, controller) => CustomScrollView(
            physics: AlwaysScrollableScrollPhysics(
              parent: controller.createScrollPhysics(),
            ),
            slivers: [
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _PrototypeAppBar(
                  leading: _BackIconButton(
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
                    app?.name ?? "App details",
                    style: typescaleTheme.titleLarge.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                  actions: [
                    _ActionMenu(
                      actions: [
                        _serverUrlMenuAction(context),
                        _switchDataSourceMenuAction(context),
                      ],
                    ),
                  ],
                  bottom: _buildPullToRefreshBottom(context, controller),
                ),
              ),
              if (isHardFailure)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorStateView(
                    message: detailState.error?.message,
                    onRetry: () => context.read<AppDetailBloc>().add(
                      AppDetailStarted(
                        appId: widget.appId,
                        initialApp: widget.initialApp,
                        preferredArchitectures: _preferredDeviceArchitectures,
                      ),
                    ),
                  ),
                )
              else ...[
                if (detailState.status == .failure && app != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        4.0,
                        padding.right + 8.0,
                        4.0,
                      ),
                      child: _InlineErrorBanner(
                        message:
                            detailState.error?.message ??
                            "Couldn't refresh app details.",
                        onRetry: () => context.read<AppDetailBloc>().add(
                          const AppDetailRefreshed(),
                        ),
                      ),
                    ),
                  ),
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SliverSkeletonizer(
                    enabled:
                        isInitialLoading ||
                        detailState.isRefreshing ||
                        controller.isRefreshing,
                    child: buildContentSliver(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class const _DetailInfoRow({
  required final String label,
  required final String value,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Flex.horizontal(
      crossAxisAlignment: .start,
      spacing: 12.0,
      children: [
        SizedBox(
          width: 112.0,
          child: Skeleton.keep(
            child: Text(
              label,
              style: typescaleTheme.bodySmall.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Flexible.tight(
          child: Text(
            value,
            style: typescaleTheme.bodyMedium.toTextStyle(
              color: colorTheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class const _MetaBadge({required final String label}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Skeleton.unite(
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shapeTheme.applyCorner(corner: shapeTheme.cornerSmall),
        color: colorTheme.surfaceContainerHighest,
        child: Padding(
          padding: const .symmetric(horizontal: 8.0, vertical: 4.0),
          child: Text(
            label,
            style: typescaleTheme.labelSmall.toTextStyle(
              color: colorTheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class const _ScreenshotPreviewCard({
  required final PrototypeScreenshot screenshot,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);

    return Skeleton.unite(
      child: SizedBox(
        width: 132.0,
        child: switch (screenshot) {
          PocPrototypeScreenshot(:final color, :final icon, :final index) =>
            Surface(
              clipBehavior: .antiAlias,
              shape: shape,
              color: color.withValues(alpha: 0.14),
              child: InkWell(
                customBorder: shape,
                overlayColor: WidgetStateLayerColor(
                  color: WidgetStatePropertyAll(color),
                  opacity: stateTheme.asWidgetStateLayerOpacity,
                ),
                onTap: onTap,
                child: Padding(
                  padding: const .all(12.0),
                  child: Flex.vertical(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .center,
                    spacing: 8.0,
                    children: [
                      Icon(icon, size: 36.0, opticalSize: 36.0, color: color),
                      Text(
                        "Screenshot ${index + 1}",
                        style: typescaleTheme.labelMedium.toTextStyle(
                          color: color,
                        ),
                        textAlign: .center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          NetworkPrototypeScreenshot(:final uri) => Surface(
            clipBehavior: .antiAlias,
            shape: shape,
            color: colorTheme.surfaceContainerHigh,
            child: Stack(
              fit: .expand,
              children: [
                Image.network(
                  uri.toString(),
                  fit: .cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Align.center(
                      child: SizedBox.square(
                        dimension: 24.0,
                        child: CircularProgressIndicator(
                          value: null,
                          strokeWidth: 2.0,
                          color: colorTheme.primary,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, _, _) => Align.center(
                    child: Icon(
                      MaterialSymbols.broken_image_rounded,
                      size: 32.0,
                      opticalSize: 32.0,
                      color: colorTheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Surface(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: shape,
                      overlayColor: WidgetStateLayerColor(
                        color: WidgetStatePropertyAll(colorTheme.onSurface),
                        opacity: stateTheme.asWidgetStateLayerOpacity,
                      ),
                      onTap: onTap,
                    ),
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

class const _PocSimilarAppCard({
  required final PrototypeAppItem app,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = _InstallStoreScope.of(context);
    return _SimilarAppCard(
      app: _AppViewData.fromPoc(app),
      installState: _mapPocInstallState(app, store),
      installActions: _mapPocInstallActions(app, store),
      onTap: onTap,
    );
  }
}

class const _BackendSimilarAppCard({
  required final AppInfo app,
  required final String categoryName,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final status = context.select<AppInstallBloc, AppInstallStatus>(
      (bloc) => bloc.state.statusOf(app.packageName),
    );
    final coordinator = _BackendInstallCoordinatorScope.of(context);
    final iconUri = context.read<AppRepository>().getIconUri(app.id);
    return _SimilarAppCard(
      app: _AppViewData.fromBackend(
        app,
        categoryName: categoryName,
        iconUri: iconUri,
      ),
      installState: _mapBackendInstallState(app, status, coordinator),
      installActions: _mapBackendInstallActions(app, coordinator),
      onTap: onTap,
    );
  }
}

class const _SimilarAppCard({
  required final _AppViewData app,
  required final _InstallViewState installState,
  required final _InstallActions installActions,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);
    return SizedBox(
      width: 160.0,
      child: Surface(
        clipBehavior: .antiAlias,
        shape: shape,
        color: colorTheme.surface,
        child: InkWell(
          customBorder: shape,
          overlayColor: WidgetStateLayerColor(
            color: WidgetStatePropertyAll(colorTheme.onSurface),
            opacity: stateTheme.asWidgetStateLayerOpacity,
          ),
          onTap: onTap,
          child: Padding(
            padding: const .all(12.0),
            child: Flex.vertical(
              crossAxisAlignment: .start,
              children: [
                _AppIconTile(spec: app.icon, size: 48.0),
                const SizedBox(height: 10.0),
                Text(
                  app.name,
                  style: typescaleTheme.titleSmall.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                Text(
                  app.developer,
                  style: typescaleTheme.labelSmall.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: .ellipsis,
                ),
                const Flexible.tight(child: SizedBox.shrink()),
                Skeleton.ignore(
                  child: SizedBox(
                    width: .infinity,
                    child: _InstallActionButton(
                      state: installState,
                      actions: installActions,
                      compact: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Fullscreen Screenshots Screen (horizontal swipe + pinch/button zoom)
// ---------------------------------------------------------------------------

class FullscreenScreenshotsScreen extends StatefulWidget {
  const new({super.key, required this.screenshots, required this.initialIndex});

  final List<PrototypeScreenshot> screenshots;
  final int initialIndex;

  @override
  State<FullscreenScreenshotsScreen> createState() =>
      _FullscreenScreenshotsScreenState();
}

class _FullscreenScreenshotsScreenState
    extends State<FullscreenScreenshotsScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highContrast = MediaQuery.highContrastOf(context);
    final darkColorTheme = ColorThemeData.fromSeed(
      sourceColor: .fromArgb(0xFF0277FF),
      brightness: .dark,
      contrastLevel: highContrast ? 1.0 : 0.0,
      variant: DynamicSchemeVariant.cmf,
      platform: DynamicSchemePlatform.phone,
      specVersion: DynamicSchemeSpecVersion.spec2026,
    );

    return ColorTheme.replaceWithData(
      data: darkColorTheme,
      child: Builder(
        builder: (context) {
          final colorTheme = ColorTheme.of(context);
          final elevationTheme = ElevationTheme.of(context);
          final shapeTheme = ShapeTheme.of(context);
          final stateTheme = StateTheme.of(context);
          final typescaleTheme = TypescaleTheme.of(context);
          final padding = MediaQuery.paddingOf(context);
          final screenshots = widget.screenshots;
          return Theme(
            data: LegacyThemeFactory.createTheme(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              scaffoldBackgroundColor: colorTheme.surfaceContainerLowest,
            ),
            child: DefaultLocalizedTextStyle(
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurface,
              ),
              child: Scaffold(
                body: Flex.vertical(
                  crossAxisAlignment: .stretch,
                  children: [
                    Padding(
                      padding: .fromLTRB(
                        padding.left + 8.0,
                        padding.top,
                        padding.right + 16.0,
                        0.0,
                      ),
                      child: SizedBox(
                        height: 64.0,
                        child: Flex.horizontal(
                          spacing: 8.0,
                          children: [
                            _BackIconButton(
                              onPressed: () => Navigator.pop(context),
                            ),
                            Flexible.tight(
                              child: Text(
                                "${_currentIndex + 1} / ${screenshots.length}",
                                style: typescaleTheme.titleLarge.toTextStyle(
                                  color: colorTheme.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Flexible.tight(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: screenshots.length,
                        onPageChanged: (index) =>
                            setState(() => _currentIndex = index),
                        itemBuilder: (context, index) =>
                            _ZoomableScreenshotPage(
                              screenshot: screenshots[index],
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ZoomableScreenshotPage extends StatefulWidget {
  const new({required this.screenshot});

  final PrototypeScreenshot screenshot;

  @override
  State<_ZoomableScreenshotPage> createState() =>
      _ZoomableScreenshotPageState();
}

class _ZoomableScreenshotPageState extends State<_ZoomableScreenshotPage> {
  final _transformController = TransformationController();
  double _scale = 1.0;

  void _setScale(double next) {
    final clamped = next.clamp(1.0, 4.0);
    setState(() {
      _scale = clamped;
      _transformController.value = Matrix4.diagonal3Values(
        clamped,
        clamped,
        1.0,
      );
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final screenshot = widget.screenshot;

    return Stack(
      children: [
        Align.center(
          child: InteractiveViewer(
            transformationController: _transformController,
            minScale: 1.0,
            maxScale: 4.0,
            onInteractionEnd: (_) => setState(
              () => _scale = _transformController.value.getMaxScaleOnAxis(),
            ),
            child: switch (screenshot) {
              PocPrototypeScreenshot(
                :final appName,
                :final color,
                :final icon,
                :final index,
              ) =>
                AspectRatio(
                  aspectRatio: 9.0 / 16.0,
                  child: Padding(
                    padding: const .all(24.0),
                    child: Surface(
                      clipBehavior: .antiAlias,
                      shape: shapeTheme.applyCorner(
                        corner: shapeTheme.cornerExtraLarge,
                      ),
                      color: color,
                      child: Flex.vertical(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .center,
                        spacing: 12.0,
                        children: [
                          Icon(
                            icon,
                            size: 72.0,
                            opticalSize: 48.0,
                            color: Colors.white,
                          ),
                          Text(
                            appName,
                            style: typescaleTheme.headlineSmallEmphasized
                                .toTextStyle(color: Colors.white),
                          ),
                          Text(
                            "Screenshot ${index + 1}",
                            style: typescaleTheme.titleMedium.toTextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              NetworkPrototypeScreenshot(:final uri, :final index) => Padding(
                padding: const .all(16.0),
                child: Image.network(
                  uri.toString(),
                  fit: .contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    final expected = loadingProgress.expectedTotalBytes;
                    final progress = expected != null && expected > 0
                        ? loadingProgress.cumulativeBytesLoaded / expected
                        : null;
                    return Align.center(
                      child: CircularProgressIndicator(
                        value: progress,
                        color: colorTheme.primary,
                      ),
                    );
                  },
                  errorBuilder: (_, _, _) => Align.center(
                    child: Flex.vertical(
                      mainAxisSize: .min,
                      crossAxisAlignment: .center,
                      spacing: 8.0,
                      children: [
                        Icon(
                          MaterialSymbols.broken_image_rounded,
                          size: 48.0,
                          opticalSize: 48.0,
                          color: colorTheme.onSurfaceVariant,
                        ),
                        Text(
                          "Couldn't load screenshot ${index + 1}",
                          style: typescaleTheme.bodyMedium.toTextStyle(
                            color: colorTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            },
          ),
        ),
        Positioned(
          right: padding.right + 16.0,
          bottom: padding.bottom + 24.0,
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 8.0,
            children: [
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom out",
                  onPressed: _scale > 1.0
                      ? () => _setScale(_scale - 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_out_rounded),
                ),
              ),
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Zoom in",
                  onPressed: _scale < 4.0
                      ? () => _setScale(_scale + 0.5)
                      : null,
                  icon: const Icon(MaterialSymbols.zoom_in_rounded),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable UI components (App icon fallback + 7-state Download/Install button)
// ---------------------------------------------------------------------------

class const _AppIconTile({
  required final _AppIconSpec spec,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final corner = size >= 72.0
        ? shapeTheme.cornerLarge
        : shapeTheme.cornerMedium;
    final fallbackIcon = Align.center(
      child: Icon(
        MaterialSymbols.android_rounded,
        size: size * 0.52,
        opticalSize: (size * 0.52).clamp(20.0, 48.0),
        color: colorTheme.onSurfaceVariant,
      ),
    );

    return Skeleton.unite(
      child: SizedBox.square(
        dimension: size,
        child: switch (spec) {
          _PocAppIconSpec(:final hasIcon, :final color, :final icon) => Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: corner),
            color: hasIcon ? color : colorTheme.surfaceContainerHigh,
            child: hasIcon
                ? Align.center(
                    child: Icon(
                      icon,
                      size: size * 0.52,
                      opticalSize: (size * 0.52).clamp(20.0, 48.0),
                      color: Colors.white,
                    ),
                  )
                : fallbackIcon,
          ),
          _NetworkAppIconSpec(:final uri, :final hasIcon) => Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: corner),
            color: colorTheme.surfaceContainerHigh,
            child: hasIcon
                ? Image.network(
                    uri.toString(),
                    width: size,
                    height: size,
                    fit: .cover,
                    loadingBuilder: (_, child, progress) =>
                        progress == null ? child : fallbackIcon,
                    errorBuilder: (_, _, _) => fallbackIcon,
                  )
                : fallbackIcon,
          ),
        },
      ),
    );
  }
}

class const _InstallActionButton({
  required final _InstallViewState state,
  required final _InstallActions actions,
  required final bool compact,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    ButtonStyle buttonStyle({
      required ButtonColor color,
      ButtonSize size = .small,
      Color? containerColor,
      Color? contentColor,
      Color? outlineColor,
    }) => LegacyThemeFactory.createButtonStyle(
      colorTheme: colorTheme,
      elevationTheme: elevationTheme,
      shapeTheme: shapeTheme,
      stateTheme: stateTheme,
      typescaleTheme: typescaleTheme,
      size: size,
      color: color,
      containerColor: containerColor,
      contentColor: contentColor,
      outlineColor: outlineColor,
      tapTargetSize: .shrinkWrap,
    );

    if (compact) {
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: switch (state) {
          _InstallViewNotInstalled() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: actions.onInstall,
            child: Text(actions.onInstall != null ? "Install" : "Unavailable"),
          ),
          _InstallViewPending() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: actions.onCancel,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          _InstallViewDownloading(:final progress) => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: actions.onCancel,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          _InstallViewInstalling() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Installing"),
              ],
            ),
          ),
          _InstallViewInstalled(hasUpdate: true) => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: actions.onInstall,
            child: const Text("Update"),
          ),
          _InstallViewInstalled() => FilledButton(
            style: buttonStyle(color: .filled),
            onPressed: actions.onOpen,
            child: const Text("Open"),
          ),
          _InstallViewUninstalling() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Removing"),
              ],
            ),
          ),
          _InstallViewFailed() => FilledButton(
            style: buttonStyle(
              color: .tonal,
              containerColor: colorTheme.errorContainer,
              contentColor: colorTheme.onErrorContainer,
            ),
            onPressed: actions.onInstall,
            child: const Text("Retry"),
          ),
        },
      );
    }

    Widget buildProgressRow({
      required String leadingLabel,
      String? trailingLabel,
      required double? progress,
    }) => Flex.vertical(
      crossAxisAlignment: .stretch,
      spacing: 6.0,
      children: [
        Flex.horizontal(
          spacing: 8.0,
          children: [
            Flexible.tight(
              child: Text(
                leadingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            if (trailingLabel != null)
              Text(
                trailingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        LinearProgressIndicator(
          value: progress,
          color: colorTheme.primary,
          backgroundColor: colorTheme.surfaceContainerHighest,
        ),
      ],
    );

    Widget buildSplitActions({
      required String secondaryLabel,
      required VoidCallback? onSecondaryPressed,
      required String primaryLabel,
      required VoidCallback? onPrimaryPressed,
    }) => Flex.horizontal(
      spacing: 12.0,
      children: [
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: OutlinedButton(
              style: buttonStyle(color: .outlined, size: .medium),
              onPressed: onSecondaryPressed,
              child: Text(secondaryLabel),
            ),
          ),
        ),
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: FilledButton(
              style: buttonStyle(color: .filled, size: .medium),
              onPressed: onPrimaryPressed,
              child: Text(primaryLabel),
            ),
          ),
        ),
      ],
    );

    return switch (state) {
      _InstallViewNotInstalled() => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled, size: .medium),
          onPressed: actions.onInstall,
          child: Text(actions.onInstall != null ? "Install" : "Not compatible"),
        ),
      ),
      _InstallViewPending(:final totalBytes, :final isUpdate) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: isUpdate ? "Waiting to update..." : "Pending...",
            trailingLabel: totalBytes != null ? _formatBytes(totalBytes) : null,
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: actions.onCancel,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallViewDownloading(
        :final progress,
        :final totalBytes,
        :final isUpdate,
      ) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 12.0,
          children: [
            buildProgressRow(
              leadingLabel: progress != null
                  ? "${isUpdate ? "Updating" : "Downloading"} · ${(progress * 100).round()}%"
                  : (isUpdate ? "Updating..." : "Downloading..."),
              trailingLabel: switch ((progress, totalBytes)) {
                (final p?, final bytes?) =>
                  "${_formatBytes((bytes * p).round())} / ${_formatBytes(bytes)}",
                (null, final bytes?) => _formatBytes(bytes),
                _ => null,
              },
              progress: progress,
            ),
            buildSplitActions(
              secondaryLabel: "Cancel",
              onSecondaryPressed: actions.onCancel,
              primaryLabel: "Open",
              onPrimaryPressed: null,
            ),
          ],
        ),
      _InstallViewInstalling(:final isUpdate) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: isUpdate ? "Updating..." : "Installing...",
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallViewInstalled(
        :final versionName,
        :final hasUpdate,
        :final updateVersionName,
      ) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 8.0,
          children: [
            buildSplitActions(
              secondaryLabel: "Uninstall",
              onSecondaryPressed: actions.onUninstall,
              primaryLabel: hasUpdate ? "Update" : "Open",
              onPrimaryPressed: hasUpdate ? actions.onInstall : actions.onOpen,
            ),
            Text(
              switch ((versionName, hasUpdate, updateVersionName)) {
                (final v?, true, final next?) =>
                  "Installed v$v · Update available (v$next)",
                (final v?, _, _) => "Installed v$v",
                (null, true, final next?) =>
                  "Installed · Update available (v$next)",
                _ => "Installed",
              },
              style: typescaleTheme.labelSmall.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
          ],
        ),
      _InstallViewUninstalling() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(leadingLabel: "Uninstalling...", progress: null),
          buildSplitActions(
            secondaryLabel: "Uninstall",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      _InstallViewFailed(:final message, :final hasPreviousInstalled) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 10.0,
          children: [
            Surface(
              clipBehavior: .antiAlias,
              shape: shapeTheme.applyCorner(corner: shapeTheme.cornerMedium),
              color: colorTheme.errorContainer,
              child: Padding(
                padding: const .fromLTRB(12.0, 6.0, 4.0, 6.0),
                child: Flex.horizontal(
                  spacing: 8.0,
                  children: [
                    Icon(
                      MaterialSymbols.error_rounded,
                      size: 18.0,
                      opticalSize: 20.0,
                      color: colorTheme.onErrorContainer,
                    ),
                    Flexible.tight(
                      child: Text(
                        message,
                        style: typescaleTheme.bodySmall.toTextStyle(
                          color: colorTheme.onErrorContainer,
                        ),
                      ),
                    ),
                    SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: IconButton(
                        style: LegacyThemeFactory.createIconButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          color: .standard,
                          size: .extraSmall,
                          iconColor: colorTheme.onErrorContainer,
                          tapTargetSize: .shrinkWrap,
                        ),
                        tooltip: "Dismiss",
                        onPressed: actions.onDismissError,
                        icon: const Icon(MaterialSymbols.close_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasPreviousInstalled)
              buildSplitActions(
                secondaryLabel: "Open",
                onSecondaryPressed: actions.onOpen,
                primaryLabel: "Try again",
                onPrimaryPressed: actions.onInstall,
              )
            else
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: FilledButton(
                  style: buttonStyle(
                    color: .tonal,
                    size: .medium,
                    containerColor: colorTheme.errorContainer,
                    contentColor: colorTheme.onErrorContainer,
                  ),
                  onPressed: actions.onInstall,
                  child: const Text("Try again"),
                ),
              ),
          ],
        ),
    };
  }
}
