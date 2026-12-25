import 'dart:async';

import 'package:app/bootstrap.dart';
import 'package:app/data/data.dart';
import 'package:app/features/app_detail/app_detail.dart';
import 'package:app/features/apps/apps.dart';
import 'package:app/features/categories/categories.dart';
import 'package:app/features/install/install.dart';
import 'package:app/features/legal/legal.dart';
import 'package:app/features/onboarding/onboarding.dart';
import 'package:app/features/search/search.dart';
import 'package:app/features/settings/settings.dart';
import 'package:app/flutter.dart';
import 'package:dynamic_color_ffi/dynamic_color.dart' as dynamic_color;
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material/material_color_utilities.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toast/toast.dart';

class const VendingApp({
  super.key,
  final VendingBootstrap? bootstrap,
  final bool? showOnboarding,
}) extends StatefulWidget {
  @override
  State<VendingApp> createState() => _VendingAppState();
}

class _VendingAppState extends State<VendingApp> {
  late final VendingBootstrap _bootstrap;
  late final bool _ownsBootstrap;

  @override
  void initState() {
    super.initState();
    _ownsBootstrap = widget.bootstrap == null;
    _bootstrap = widget.bootstrap ?? VendingBootstrap();
    if (_ownsBootstrap) {
      unawaited(_bootstrap.initialize());
    }
  }

  @override
  void dispose() {
    if (_ownsBootstrap) {
      unawaited(_bootstrap.dispose());
    }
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

  void _onInstallNotice(BuildContext context, AppInstallState state) {
    final notice = state.notice;
    if (notice == null) return;
    switch (notice) {
      case AppInstallOpened(:final packageName, :final appName):
        Toast.show("Открытие ${appName ?? packageName}...", cancelCurrent: true);
      case AppInstallOpenFailed(:final packageName, :final appName):
        Toast.show(
          "Не удалось открыть ${appName ?? packageName}.",
          cancelCurrent: true,
        );
    }
    context.read<AppInstallBloc>().add(const AppInstallNoticeDismissed());
  }

  void _openAppDetail(BuildContext context, AppInfo app) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AppDetailPage(appId: app.id, initialApp: app),
      ),
    );
  }

  void _openSearch(BuildContext context, AppCategory? category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (searchContext) => AppSearchPage(
          category: category,
          onAppSelected: (app) => _openAppDetail(searchContext, app),
        ),
      ),
    );
  }

  void _openCategoryApps(BuildContext context, AppCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (categoryContext) => AppsPage(
          category: category,
          onAppSelected: (app) => _openAppDetail(categoryContext, app),
          onSearchPressed: (activeCategory) =>
              _openSearch(categoryContext, activeCategory ?? category),
        ),
      ),
    );
  }

  void _openCategories(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (categoriesContext) => CategoriesPage(
          onCategorySelected: (category) =>
              _openCategoryApps(categoriesContext, category),
        ),
      ),
    );
  }

  void _openPrivacyPolicy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyPage()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (settingsContext) => SettingsPage(
          defaultApiBaseUri: _bootstrap.defaultApiBaseUri,
          onReplayOnboarding: () => Navigator.of(settingsContext)
              .pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: _buildOnboarding),
                (_) => false,
              ),
          onPrivacyPolicyPressed: () => _openPrivacyPolicy(settingsContext),
        ),
      ),
    );
  }

  Widget _buildStoreHome(BuildContext context) => AppsPage(
    onAppSelected: (app) => _openAppDetail(context, app),
    onSearchPressed: (category) => _openSearch(context, category),
    onCategoriesPressed: () => _openCategories(context),
    onSettingsPressed: () => _openSettings(context),
  );

  Widget _buildOnboarding(BuildContext context) => OnboardingPage(
    onShown: () => unawaited(_bootstrap.settingsRepository.setFirstRun(false)),
    onCompleted: () {
      unawaited(_bootstrap.settingsRepository.setFirstRun(false));
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (storeContext, _, _) => _buildStoreHome(storeContext),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          ),
        ),
      );
    },
    onPrivacyPolicyPressed: () => _openPrivacyPolicy(context),
  );

  Widget _buildApp(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppRepository>.value(value: _bootstrap.appRepository),
      RepositoryProvider<CategoryRepository>.value(
        value: _bootstrap.categoryRepository,
      ),
      RepositoryProvider<BuildRepository>.value(
        value: _bootstrap.buildRepository,
      ),
      RepositoryProvider<PackageManagerRepository>.value(
        value: _bootstrap.packageManagerRepository,
      ),
      RepositoryProvider<PackageInstallRepository>.value(
        value: _bootstrap.packageInstallRepository,
      ),
    ],
    child: BlocProvider<AppInstallBloc>(
      create: (context) => AppInstallBloc(
        packageInstallRepository: context.read<PackageInstallRepository>(),
        packageManagerRepository: context.read<PackageManagerRepository>(),
        buildRepository: context.read<BuildRepository>(),
      )..add(const AppInstallSubscriptionRequested()),
      child: _AppInstallLifecycleObserver(
        child: BlocListener<AppInstallBloc, AppInstallState>(
          listenWhen: (previous, current) =>
              current.notice != null && previous.notice != current.notice,
          listener: _onInstallNotice,
          child: RawMaterialApp(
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
            home: Builder(
              builder:
                  (widget.showOnboarding ??
                      _bootstrap.settingsRepository.currentSettings.isFirstRun)
                  ? _buildOnboarding
                  : _buildStoreHome,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<SettingsRepository>.value(
        value: _bootstrap.settingsRepository,
        child: BlocProvider<SettingsCubit>(
          create: (context) => SettingsCubit(
            settingsRepository: context.read<SettingsRepository>(),
          ),
          child: BlocBuilder<SettingsCubit, AppSettings>(
            buildWhen: (previous, current) =>
                previous.themeMode != current.themeMode ||
                previous.useDynamicColor != current.useDynamicColor,
            builder: (context, settings) => VendingTheme(
              themeMode: settings.themeMode,
              useDynamicColor: settings.useDynamicColor,
              child: Builder(key: GlobalObjectKey(this), builder: _buildApp),
            ),
          ),
        ),
      );
}

class const _AppInstallLifecycleObserver({required final Widget child})
    extends StatefulWidget {
  @override
  State<_AppInstallLifecycleObserver> createState() =>
      _AppInstallLifecycleObserverState();
}

class _AppInstallLifecycleObserverState
    extends State<_AppInstallLifecycleObserver>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    if (lifecycleState != null && lifecycleState != .resumed) {
      context.read<AppInstallBloc>().add(
        const AppInstallForegroundChanged(isForeground: false),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    context.read<AppInstallBloc>().add(
      AppInstallForegroundChanged(isForeground: state == .resumed),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class const VendingTheme({
  super.key,
  final AppThemeMode themeMode = .system,
  final bool useDynamicColor = true,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<VendingTheme> createState() => _VendingThemeState();
}

class _VendingThemeState extends State<VendingTheme> {
  Widget _buildTypefaceTheme(BuildContext context, Widget child) =>
      TypefaceTheme.replaceWithData(
        data: TypefaceThemeData.defaults(overrides: _typography.typeface),
        child: child,
      );

  Widget _buildReferenceThemes(BuildContext context, Widget child) =>
      CombiningBuilder(
        useOuterContext: true,
        builders: [_buildTypefaceTheme],
        child: child,
      );

  Widget _buildColorTheme(BuildContext context, Widget child) {
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final isDark = switch (widget.themeMode) {
      .system => platformBrightness == .dark,
      .light => false,
      .dark => true,
    };
    final highContrast = MediaQuery.highContrastOf(context);
    final contrastLevel = highContrast ? 1.0 : 0.0;

    final fallbackScheme = DynamicScheme.withDefaults(
      sourceColor: .fromArgb(0xFF0277FF),
      isDark: isDark,
      contrastLevel: contrastLevel,
      variant: _variant,
      platform: .phone,
      specVersion: .spec2026,
    );

    final colorTheme = widget.useDynamicColor
        ? dynamic_color.DynamicColor.dynamicColorSchemeWithFallback(
            fallbackScheme,
          ).toColorTheme()
        : ColorThemeData.fromDynamicScheme(fallbackScheme);

    return ColorTheme.replaceWithData(data: colorTheme, child: child);
  }

  Widget _buildSpringTheme(BuildContext context, Widget child) =>
      SpringTheme(data: const .defaultsExpressive(), child: child);

  Widget _buildTypescaleTheme(BuildContext context, Widget child) =>
      TypescaleTheme.replaceWithData(
        data: .defaultsOf(context, overrides: _typography.typescale),
        child: child,
      );

  Widget _buildSystemThemes(BuildContext context, Widget child) =>
      CombiningBuilder(
        useOuterContext: true,
        builders: [_buildColorTheme, _buildSpringTheme, _buildTypescaleTheme],
        child: child,
      );

  Widget _buildSkeletonizerTheme(BuildContext context, Widget child) {
    final colorTheme = ColorTheme.of(context);
    return SkeletonizerConfig(
      data: .new(
        effectResolver: (_) => ShimmerEffect(
          baseColor: colorTheme.surfaceContainerLow,
          highlightColor: colorTheme.surfaceContainerHigh,
        ),
      ),
      child: child,
    );
  }

  Widget _buildComponentThemes(BuildContext context, Widget child) =>
      CombiningBuilder(
        useOuterContext: true,
        builders: [_buildSkeletonizerTheme],
        child: child,
      );

  Widget _buildLegacyThemes(BuildContext context, Widget child) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return Theme(
      data: LegacyThemeFactory.createTheme(
        colorTheme: colorTheme,
        elevationTheme: elevationTheme,
        shapeTheme: shapeTheme,
        stateTheme: stateTheme,
        typescaleTheme: typescaleTheme,
        scaffoldBackgroundColor: colorTheme.surfaceContainer,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) => CombiningBuilder(
    useOuterContext: false,
    builders: [
      _buildReferenceThemes,
      _buildSystemThemes,
      _buildComponentThemes,
      _buildLegacyThemes,
    ],
    child: widget.child,
  );

  static const _variant = DynamicSchemeVariant.cmf;
  static const _typography = TypographyDefaults.expressive2026;
}
