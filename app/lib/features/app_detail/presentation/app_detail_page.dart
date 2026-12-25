import 'package:app/data/data.dart';
import 'package:app/features/app_detail/bloc/app_detail_bloc.dart';
import 'package:app/features/app_detail/presentation/app_detail_formatters.dart';
import 'package:app/features/app_detail/presentation/app_detail_install_section.dart';
import 'package:app/features/app_detail/presentation/app_detail_widgets.dart';
import 'package:app/features/app_detail/presentation/fullscreen_screenshots_page.dart';
import 'package:app/features/install/install.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Production application detail screen for ITMO.Market.
///
/// Loads full application metadata, icon availability, screenshots, category
/// information, and architecture-matched APK builds via [AppDetailBloc], and
/// coordinates real installation, update, uninstallation, and launch actions
/// through [AppInstallBloc].
class const AppDetailPage({
  super.key,
  required final String appId,
  final AppInfo? initialApp,
  final AppCategory? initialCategory,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<AppDetailBloc>(
    create: (context) =>
        AppDetailBloc(
          appRepository: context.read<AppRepository>(),
          categoryRepository: context.read<CategoryRepository>(),
          buildRepository: context.read<BuildRepository>(),
          packageManagerRepository: context.read<PackageManagerRepository>(),
        )..add(
          AppDetailStarted(
            appId: appId,
            initialApp: initialApp,
            initialCategory: initialCategory,
          ),
        ),
    child: _AppDetailView(
      appId: appId,
      initialApp: initialApp,
      initialCategory: initialCategory,
    ),
  );
}

class const _AppDetailView({
  required final String appId,
  final AppInfo? initialApp,
  final AppCategory? initialCategory,
}) extends StatefulWidget {
  @override
  State<_AppDetailView> createState() => _AppDetailViewState();
}

class _AppDetailViewState extends State<_AppDetailView>
    with WidgetsBindingObserver {
  String? _lastSyncedPackageName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.initialApp case final initialApp?) {
      _syncPackage(initialApp.packageName);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != .resumed || !mounted) return;
    final packageName =
        context.read<AppDetailBloc>().state.app?.packageName ??
        widget.initialApp?.packageName;
    if (packageName != null) {
      _syncPackage(packageName, force: true);
    }
    // Re-evaluate install permission status in case the user just returned
    // from Android's "Install unknown apps" settings screen.
    setState(() {});
  }

  void _syncPackage(String packageName, {bool force = false}) {
    if (!force && _lastSyncedPackageName == packageName) return;
    _lastSyncedPackageName = packageName;
    context.read<AppInstallBloc>().add(
      AppInstallPackagesSynced(packageNames: [packageName]),
    );
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<AppDetailBloc>();
    final done = bloc.stream
        .firstWhere((state) => !state.isRefreshing && !state.isLoading)
        .then<void>((_) {}, onError: (_, _) {});
    bloc.add(const AppDetailRefreshed());
    await done;
  }

  void _openScreenshots({
    required String appId,
    required String appName,
    required List<Uri> screenshotUris,
    required int index,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FullscreenScreenshotsPage(
        appId: appId,
        appName: appName,
        screenshotUris: screenshotUris,
        initialIndex: index,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);

    final detailState = context.watch<AppDetailBloc>().state;
    final appRepository = context.read<AppRepository>();
    final packageManagerRepository = context.read<PackageManagerRepository>();

    final app = detailState.app;
    final packageName = app?.packageName;

    final installSnapshot = context
        .select<
          AppInstallBloc,
          ({
            AppInstallStatus status,
            bool isUpdating,
            bool hasPreviousInstalled,
          })
        >(
          (bloc) => packageName != null
              ? (
                  status: bloc.state.statusOf(packageName),
                  isUpdating: bloc.state.isUpdating(packageName),
                  hasPreviousInstalled:
                      bloc.state.previousInstalledOf(packageName) != null,
                )
              : (
                  status: const .notInstalled(),
                  isUpdating: false,
                  hasPreviousInstalled: false,
                ),
        );

    final isInitialLoading =
        detailState.status == .initial || detailState.isLoading;
    final isHardFailure = detailState.status == .failure && app == null;
    final activeBuild = detailState.activeBuild;
    final needsUnknownSourcesPermission =
        packageManagerRepository.isSupported &&
        !packageManagerRepository.canRequestPackageInstalls();

    Widget buildContentSliver() {
      if (app == null) {
        return const _AppDetailContentSliver(
          app: skeletonAppDetail,
          categoryName: "Образование",
          iconUri: null,
          hasIcon: false,
          installStatus: .notInstalled(),
          isUpdating: false,
          hasPreviousInstalled: false,
          needsUnknownSourcesPermission: false,
          screenshotUris: [],
          latestBuilds: [],
          activeBuild: null,
          recommendedBuild: null,
          isMetadataLoading: true,
        );
      }

      final categoryName = detailState.category?.name ?? "";
      final iconUri = detailState.iconUri ?? appRepository.getIconUri(app.id);
      final hasIcon = isInitialLoading || detailState.hasIcon;
      final installBloc = context.read<AppInstallBloc>();

      return _AppDetailContentSliver(
        app: app,
        categoryName: categoryName,
        iconUri: iconUri,
        hasIcon: hasIcon,
        installStatus: installSnapshot.status,
        isUpdating: installSnapshot.isUpdating,
        hasPreviousInstalled: installSnapshot.hasPreviousInstalled,
        needsUnknownSourcesPermission: needsUnknownSourcesPermission,
        screenshotUris: detailState.screenshotUris,
        latestBuilds: detailState.latestBuilds,
        activeBuild: activeBuild,
        recommendedBuild: detailState.recommendedBuild,
        isMetadataLoading: isInitialLoading,
        onInstall: activeBuild != null
            ? () {
                if (installSnapshot.status case AppDownloaded(:final buildId)
                    when buildId == activeBuild.id) {
                  installBloc.add(
                    AppInstallInstallRequested(app: app, build: activeBuild),
                  );
                } else {
                  installBloc.add(
                    AppInstallDownloadRequested(
                      app: app,
                      build: activeBuild,
                      autoInstall: true,
                    ),
                  );
                }
              }
            : null,
        onCancel: () => installBloc.add(
          AppInstallDownloadCancelled(packageName: app.packageName),
        ),
        onOpen: () => installBloc.add(
          AppInstallOpenRequested(
            packageName: app.packageName,
            appName: app.name,
          ),
        ),
        onUninstall: () => installBloc.add(
          AppInstallUninstallRequested(packageName: app.packageName),
        ),
        onDismissError: () => installBloc.add(
          AppInstallDownloadCancelled(packageName: app.packageName),
        ),
        onOpenUnknownSourcesSettings:
            packageManagerRepository.openInstallUnknownAppsSettings,
        onSelectBuild: (build) => context.read<AppDetailBloc>().add(
          AppDetailBuildSelected(buildId: build.id),
        ),
        onOpenScreenshot: (index) => _openScreenshots(
          appId: app.id,
          appName: app.name,
          screenshotUris: detailState.screenshotUris,
          index: index,
        ),
      );
    }

    return BlocListener<AppDetailBloc, AppDetailState>(
      listenWhen: (previous, current) =>
          current.status == .success &&
          current.app != null &&
          (previous.status != .success ||
              previous.app?.packageName != current.app?.packageName),
      listener: (context, state) {
        if (state.app case final loadedApp?) {
          _syncPackage(loadedApp.packageName, force: true);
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
                builder: (context, _) => SliverAppBar.small(
                  leading: AppBarBackButton(
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(app?.name ?? "О приложении"),
                  bottom: buildDefaultPullToRefreshBottom(
                    context,
                    controller,
                  ),
                ),
              ),
              if (isHardFailure)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppDetailErrorStateView(
                    message: detailState.error?.message,
                    onRetry: () => context.read<AppDetailBloc>().add(
                      AppDetailStarted(
                        appId: widget.appId,
                        initialApp: widget.initialApp,
                        initialCategory: widget.initialCategory,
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
                      child: AppDetailInlineErrorBanner(
                        message:
                            detailState.error?.message ??
                            "Не удалось обновить данные приложения.",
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

class const _AppDetailContentSliver({
  required final AppInfo app,
  required final String categoryName,
  required final Uri? iconUri,
  required final bool hasIcon,
  required final AppInstallStatus installStatus,
  required final bool isUpdating,
  required final bool hasPreviousInstalled,
  required final bool needsUnknownSourcesPermission,
  required final List<Uri> screenshotUris,
  required final List<AppBuild> latestBuilds,
  required final AppBuild? activeBuild,
  required final AppBuild? recommendedBuild,
  required final bool isMetadataLoading,
  final VoidCallback? onInstall,
  final VoidCallback? onCancel,
  final VoidCallback? onOpen,
  final VoidCallback? onUninstall,
  final VoidCallback? onDismissError,
  final VoidCallback? onOpenUnknownSourcesSettings,
  final ValueChanged<AppBuild>? onSelectBuild,
  final ValueChanged<int>? onOpenScreenshot,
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
    final developer = app.developer.trim();
    final trimmedCategory = categoryName.trim();
    final shortDescription = app.shortDescription.trim();
    final fullDescription = app.fullDescription.trim();
    final showFullDescription =
        fullDescription.isNotEmpty && fullDescription != shortDescription;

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
                      AppDetailIcon(iconUri: iconUri, hasIcon: hasIcon),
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
                            if (developer.isNotEmpty)
                              Text(
                                developer,
                                style: typescaleTheme.titleSmall.toTextStyle(
                                  color: colorTheme.primary,
                                ),
                              ),
                            const SizedBox(height: 4.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 6.0,
                              children: [
                                if (trimmedCategory.isNotEmpty)
                                  AppDetailMetaBadge(label: trimmedCategory),
                                AppDetailMetaBadge(label: app.ageRatingLabel),
                                if (activeBuild != null) ...[
                                  AppDetailMetaBadge(
                                    label: "v${activeBuild.versionName}",
                                  ),
                                  AppDetailMetaBadge(
                                    label: formatBytes(activeBuild.sizeInBytes),
                                  ),
                                  AppDetailMetaBadge(
                                    label: activeBuild.architecture,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Skeleton.unite(
                    child: AppDetailInstallSection(
                      status: installStatus,
                      activeBuild: activeBuild,
                      isUpdating: isUpdating,
                      hasPreviousInstalled: hasPreviousInstalled,
                      needsUnknownSourcesPermission:
                          needsUnknownSourcesPermission,
                      onInstall: onInstall,
                      onCancel: onCancel,
                      onOpen: onOpen,
                      onUninstall: onUninstall,
                      onDismissError: onDismissError,
                      onOpenUnknownSourcesSettings:
                          onOpenUnknownSourcesSettings,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (screenshotUris.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Скриншоты",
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
              itemCount: screenshotUris.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) => AppScreenshotPreviewCard(
                appId: app.id,
                index: index,
                totalCount: screenshotUris.length,
                uri: screenshotUris[index],
                onTap: () => onOpenScreenshot?.call(index),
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
                      "О приложении",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  if (shortDescription.isNotEmpty)
                    Text(
                      shortDescription,
                      style: typescaleTheme.bodyLarge.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  if (showFullDescription)
                    Text(
                      fullDescription,
                      style: typescaleTheme.bodyMedium.toTextStyle(
                        color: colorTheme.onSurfaceVariant,
                      ),
                    ),
                  if (shortDescription.isEmpty && !showFullDescription)
                    Text(
                      "Описание отсутствует.",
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
            padding.bottom + 16.0,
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
                      "Сведения и сборки",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  AppDetailInfoRow(label: "Пакет", value: app.packageName),
                  if (trimmedCategory.isNotEmpty)
                    AppDetailInfoRow(
                      label: "Категория",
                      value: trimmedCategory,
                    ),
                  AppDetailInfoRow(
                    label: "Возраст",
                    value: app.ageRatingLabel,
                  ),
                  if (activeBuild != null) ...[
                    AppDetailInfoRow(
                      label: "Версия",
                      value:
                          "${activeBuild.versionName} (${activeBuild.versionCode})",
                    ),
                    AppDetailInfoRow(
                      label: "Архитектура",
                      value: activeBuild.architecture,
                    ),
                    AppDetailInfoRow(
                      label: "APK-файл",
                      value: activeBuild.fileName,
                    ),
                    AppDetailInfoRow(
                      label: "Размер",
                      value: formatBytes(activeBuild.sizeInBytes),
                    ),
                    AppDetailInfoRow(
                      label: "Дата выпуска",
                      value: formatReleaseDate(activeBuild.createdAt),
                    ),
                  ] else if (!isMetadataLoading)
                    Text(
                      "Для этого устройства нет совместимых APK-сборок.",
                      style: typescaleTheme.bodyMedium.toTextStyle(
                        color: colorTheme.error,
                      ),
                    ),
                  if (latestBuilds.length > 1 ||
                      (activeBuild == null && latestBuilds.isNotEmpty)) ...[
                    const SizedBox(height: 4.0),
                    Skeleton.keep(
                      child: Text(
                        "Доступные архитектуры",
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
                              onPressed: onSelectBuild != null
                                  ? () => onSelectBuild!(build)
                                  : null,
                              child: Text(
                                build.id == recommendedBuild?.id
                                    ? "${build.architecture} (Рекомендуется)"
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
      ],
    );
  }
}
