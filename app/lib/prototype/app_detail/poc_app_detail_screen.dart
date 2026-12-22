import 'package:app/flutter.dart';
import 'package:app/prototype/app_detail/app_detail_content.dart';
import 'package:app/prototype/app_detail/app_detail_screen.dart';
import 'package:app/prototype/app_detail/app_detail_widgets.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/screenshots/screenshots.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PocAppDetailScreen extends StatefulWidget {
  const new({super.key, required this.app});

  final PrototypeAppItem app;

  @override
  State<PocAppDetailScreen> createState() => _PocAppDetailScreenState();
}

class _PocAppDetailScreenState extends State<PocAppDetailScreen> {
  ScreenState _screenState = .content;
  late final List<PrototypeAppBuild> _latestBuilds;
  late final PrototypeAppBuild? _recommendedBuild;
  PrototypeAppBuild? _selectedBuild;

  @override
  void initState() {
    super.initState();
    _latestBuilds = latestBuildsForApp(widget.app.id);
    _recommendedBuild = selectRecommendedBuild(_latestBuilds);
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
    final store = InstallStoreScope.of(context);
    final app = widget.app;
    final similarApps = similarAppsFor(app);
    final activeBuild = _selectedBuild;
    final buildsById = {for (final b in _latestBuilds) b.id: b};

    final Widget detailContent = AppDetailContentSliver(
      app: AppViewData.fromPoc(app),
      installState: mapPocInstallState(app, store, targetBuild: activeBuild),
      installActions: mapPocInstallActions(
        app,
        store,
        targetBuild: activeBuild,
      ),
      screenshots: _screenshotsFor(app),
      latestBuilds: [
        for (final b in _latestBuilds) AppBuildViewData.fromPoc(b),
      ],
      activeBuild: activeBuild != null
          ? AppBuildViewData.fromPoc(activeBuild)
          : null,
      recommendedBuild: _recommendedBuild != null
          ? AppBuildViewData.fromPoc(_recommendedBuild)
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
          PocSimilarAppCard(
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
              builder: (context, _) => PrototypeAppBar(
                leading: BackIconButton(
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
                  ScreenStateMenu(
                    current: _screenState,
                    states: const [.content, .loading, .error],
                    extraActions: [
                      (
                        label: "Simulate update available",
                        icon: MaterialSymbols.system_update_rounded,
                        onPressed: () =>
                            InstallStoreScope.of(context)
                                .simulateUpdateAvailable(app),
                      ),
                      (
                        label: "Simulate install failure",
                        icon: MaterialSymbols.warning_rounded,
                        onPressed: () => InstallStoreScope.of(context)
                            .simulateFailure(
                              app.packageName,
                              "Installation failed: network connection interrupted.",
                            ),
                      ),
                      switchDataSourceMenuAction(context),
                    ],
                    onChanged: (state) => setState(() => _screenState = state),
                  ),
                ],
                bottom: buildPullToRefreshBottom(context, controller),
              ),
            ),
            ...switch (_screenState) {
              .error => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorStateView(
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
