import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/data/models/models.dart';
import 'package:app/prototype/app_detail/app_detail_content.dart';
import 'package:app/prototype/app_detail/app_detail_screen.dart';
import 'package:app/prototype/app_detail/app_detail_widgets.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/screenshots/screenshots.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const BackendAppDetailScreen({
  super.key,
  required final String appId,
  final AppInfo? initialApp,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final deviceAbis = context
        .read<PackageManagerRepository>()
        .supportedArchitectures;
    final architectures = deviceAbis.isNotEmpty
        ? deviceAbis
        : preferredDeviceArchitectures;
    return BlocProvider<AppDetailBloc>(
      create: (context) =>
          AppDetailBloc(
            appRepository: context.read<AppRepository>(),
            categoryRepository: context.read<CategoryRepository>(),
            buildRepository: context.read<BuildRepository>(),
          )..add(
            AppDetailStarted(
              appId: appId,
              initialApp: initialApp,
              preferredArchitectures: architectures,
            ),
          ),
      child: _BackendAppDetailView(appId: appId, initialApp: initialApp),
    );
  }
}

class const _BackendAppDetailView({
  required final String appId,
  final AppInfo? initialApp,
}) extends StatefulWidget {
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
    final coordinator = BackendInstallCoordinatorScope.of(context);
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
        return AppDetailContentSliver(
          app: AppViewData.fromPoc(pocApps.first),
          installState: const InstallViewNotInstalled(),
          installActions: InstallActions.empty,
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

      return AppDetailContentSliver(
        app: AppViewData.fromBackend(
          app,
          categoryName: categoryName,
          iconUri: iconUri,
          hasIcon: hasIcon,
        ),
        installState: mapBackendInstallState(
          app,
          installStatus,
          coordinator,
          targetBuild: activeBuild,
        ),
        installActions: mapBackendInstallActions(
          app,
          coordinator,
          targetBuild: activeBuild,
          allowInstallWithoutBuild: false,
        ),
        screenshots: screenshots,
        latestBuilds: [
          for (final b in detailState.latestBuilds)
            AppBuildViewData.fromBackend(b),
        ],
        activeBuild: activeBuild != null
            ? AppBuildViewData.fromBackend(activeBuild)
            : null,
        recommendedBuild: detailState.recommendedBuild != null
            ? AppBuildViewData.fromBackend(detailState.recommendedBuild!)
            : null,
        isMetadataLoading: isInitialLoading,
        onSelectBuild: (selected) =>
            setState(() => _selectedBuildId = selected.id),
        onOpenScreenshot: (index) => _openScreenshots(screenshots, index),
        similarAppCards: [
          for (final similar in detailState.similarApps)
            BackendSimilarAppCard(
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
                builder: (context, _) => PrototypeAppBar(
                  leading: BackIconButton(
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
                    ActionMenu(
                      actions: [
                        serverUrlMenuAction(context),
                        switchDataSourceMenuAction(context),
                      ],
                    ),
                  ],
                  bottom: buildPullToRefreshBottom(context, controller),
                ),
              ),
              if (isHardFailure)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateView(
                    message: detailState.error?.message,
                    onRetry: () {
                      final deviceAbis = context
                          .read<PackageManagerRepository>()
                          .supportedArchitectures;
                      context.read<AppDetailBloc>().add(
                        AppDetailStarted(
                          appId: widget.appId,
                          initialApp: widget.initialApp,
                          preferredArchitectures: deviceAbis.isNotEmpty
                              ? deviceAbis
                              : preferredDeviceArchitectures,
                        ),
                      );
                    },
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
                      child: InlineErrorBanner(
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
