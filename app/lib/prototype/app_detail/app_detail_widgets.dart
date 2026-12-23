import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const DetailInfoRow({
  super.key,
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

class const MetaBadge({super.key, required final String label})
    extends StatelessWidget {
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

class const ScreenshotPreviewCard({
  super.key,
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

class const PocSimilarAppCard({
  super.key,
  required final PrototypeAppItem app,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final store = InstallStoreScope.of(context);
    return SimilarAppCard(
      app: AppViewData.fromPoc(app),
      installState: mapPocInstallState(app, store),
      installActions: mapPocInstallActions(app, store),
      onTap: onTap,
    );
  }
}

class const BackendSimilarAppCard({
  super.key,
  required final AppInfo app,
  required final String categoryName,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final status = context.select<AppInstallBloc, AppInstallStatus>(
      (bloc) => bloc.state.statusOf(app.packageName),
    );
    final coordinator = BackendInstallCoordinatorScope.of(context);
    final iconUri = context.read<AppRepository>().getIconUri(app.id);
    return SimilarAppCard(
      app: AppViewData.fromBackend(
        app,
        categoryName: categoryName,
        iconUri: iconUri,
      ),
      installState: mapBackendInstallState(app, status, coordinator),
      installActions: mapBackendInstallActions(app, coordinator),
      onTap: onTap,
    );
  }
}

class const SimilarAppCard({
  super.key,
  required final AppViewData app,
  required final InstallViewState installState,
  required final InstallActions installActions,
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
                AppIconTile(spec: app.icon, size: 48.0),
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
                    child: InstallActionButton(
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
