import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/shared/app_icon_tile.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const PocAppListItem({
  super.key,
  required final PrototypeAppItem app,
  final bool isFirst = false,
  final bool isLast = false,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = InstallStoreScope.of(context);
    return AppListItem(
      app: AppViewData.fromPoc(app),
      installState: mapPocInstallState(app, store),
      installActions: mapPocInstallActions(app, store),
      isFirst: isFirst,
      isLast: isLast,
      onTap: onTap,
    );
  }
}

class const BackendAppListItem({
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
    final coordinator = BackendInstallCoordinatorScope.of(context);
    final iconUri = context.read<AppRepository>().getIconUri(app.id);
    return AppListItem(
      app: AppViewData.fromBackend(
        app,
        categoryName: categoryName,
        iconUri: iconUri,
      ),
      installState: mapBackendInstallState(app, status, coordinator),
      installActions: mapBackendInstallActions(app, coordinator),
      isFirst: isFirst,
      isLast: isLast,
      onTap: onTap,
    );
  }
}

class const AppListItem({
  super.key,
  required final AppViewData app,
  required final InstallViewState installState,
  required final InstallActions installActions,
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
      InstallViewPending(:final isUpdate) => (
        isUpdate ? "Waiting to update..." : "Pending...",
        colorTheme.primary,
      ),
      InstallViewDownloading(:final progress, :final isUpdate) => (
        progress != null
            ? "${isUpdate ? "Updating" : "Downloading"} · ${(progress * 100).round()}%"
            : (isUpdate ? "Updating..." : "Downloading..."),
        colorTheme.primary,
      ),
      InstallViewInstalling(:final isUpdate) => (
        isUpdate ? "Updating..." : "Installing...",
        colorTheme.primary,
      ),
      InstallViewUninstalling() => (
        "Uninstalling...",
        colorTheme.onSurfaceVariant,
      ),
      InstallViewFailed() => ("Installation failed", colorTheme.error),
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
          leading: AppIconTile(spec: app.icon, size: 56.0),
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
              InstallViewPending() ||
              InstallViewDownloading() ||
              InstallViewInstalling() ||
              InstallViewUninstalling() => const _ListItemLoadingIndicator(
                size: 24.0,
              ),
              InstallViewInstalled(hasUpdate: true) => SizedTouchTarget(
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
              InstallViewInstalled() => SizedTouchTarget(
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
