import 'package:app/data/models/models.dart';
import 'package:app/features/app_detail/presentation/app_detail_formatters.dart';
import 'package:app/flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Placeholder application shown beneath `SliverSkeletonizer` when
/// `AppDetailPage` is opened by `appId` without an `initialApp`.
const AppInfo skeletonAppDetail = AppInfo(
  id: "skeleton-detail",
  name: "my.itmo",
  shortDescription: "Официальное приложение для студентов Университета ИТМО.",
  fullDescription:
      "Расписание занятий, карта кампусов, университетские сервисы и объявления в одном месте.",
  ageRating: 0,
  categoryId: "skeleton-category",
  developer: "Университет ИТМО",
  packageName: "ru.itmo.companion",
);

/// Pinned top app bar for `AppDetailPage` supporting pull-to-refresh bottom
/// content and Material 3 Expressive surface styling.
class const AppDetailAppBar({
  super.key,
  required final Widget title,
  final Widget? leading,
  final List<Widget> actions = const [],
  final PreferredSizeWidget? bottom,
}) extends StatefulWidget {
  @override
  State<AppDetailAppBar> createState() => _AppDetailAppBarState();
}

class _AppDetailAppBarState extends State<AppDetailAppBar> {
  static const _height = 64.0;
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
    return SliverStaticPersistentHeaderBuilder(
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
}

/// Standard 48x48dp back button matching the main app's navigation chrome.
class const AppDetailBackButton({
  super.key,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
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
        tooltip: "Назад",
        onPressed: onPressed,
        icon: const ArrowBackIcon(),
      ),
    );
  }
}

/// Builds the pull-to-refresh bottom progress indicator shared by
/// `AppDetailAppBar`.
PreferredSizeWidget buildAppDetailPullToRefreshBottom(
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

/// Rounded application icon tile backed by a network URI with a graceful
/// Android icon fallback when unavailable or loading.
class const AppDetailIcon({
  super.key,
  final Uri? iconUri,
  final bool hasIcon = true,
  final double size = 76.0,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final fallback = Align.center(
      child: Icon(
        MaterialSymbols.android_rounded,
        size: size * 0.48,
        opticalSize: 36.0,
        color: colorTheme.onSurfaceVariant,
      ),
    );

    return Skeleton.leaf(
      child: SizedBox.square(
        dimension: size,
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerLarge),
          color: colorTheme.surfaceContainerHigh,
          child: hasIcon && iconUri != null
              ? Image.network(
                  iconUri!.toString(),
                  width: size,
                  height: size,
                  fit: .cover,
                  loadingBuilder: (_, child, loadingProgress) =>
                      loadingProgress == null ? child : fallback,
                  errorBuilder: (_, _, _) => fallback,
                )
              : fallback,
        ),
      ),
    );
  }
}

/// Compact metadata pill rendered in the app detail header (category, age
/// rating, version, APK size, architecture).
class const AppDetailMetaBadge({super.key, required final String label})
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

/// Two-column key-value metadata row used in the "App info & builds" card.
class const AppDetailInfoRow({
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

/// Horizontally scrollable screenshot preview thumbnail with `Hero` transition
/// and ripple touch feedback.
class const AppScreenshotPreviewCard({
  super.key,
  required final String appId,
  required final int index,
  required final int totalCount,
  required final Uri uri,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final shape = shapeTheme.applyCorner(corner: shapeTheme.cornerLarge);

    return Skeleton.unite(
      child: Semantics(
        button: true,
        label: "Скриншот ${index + 1} из $totalCount",
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shape,
          color: colorTheme.surfaceContainerHigh,
          child: Stack(
            fit: .passthrough,
            children: [
              Hero(
                tag: screenshotHeroTag(appId, index),
                child: Image.network(
                  uri.toString(),
                  fit: .fitHeight,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return SizedBox(
                          width: 124.0,
                          child: Align.center(
                            child: SizedBox.square(
                              dimension: 24.0,
                              child: CircularProgressIndicator(
                                value: null,
                                strokeWidth: 2.0,
                                color: colorTheme.primary,
                              ),
                            ),
                          ),
                        );
                      },
                  errorBuilder: (_, _, _) => SizedBox(
                    width: 124.0,
                    child: Align.center(
                      child: Icon(
                        MaterialSymbols.broken_image_rounded,
                        size: 32.0,
                        opticalSize: 32.0,
                        color: colorTheme.onSurfaceVariant,
                      ),
                    ),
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
      ),
    );
  }
}

/// Inline banner displayed when a refresh fails while previously loaded app
/// details are still on screen.
class const AppDetailInlineErrorBanner({
  super.key,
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
                child: const Text("Повторить"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-viewport error state displayed when the initial detail load fails with
/// no cached `AppInfo` available.
class const AppDetailErrorStateView({
  super.key,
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
              "Не удалось загрузить приложение",
              style: typescaleTheme.titleMedium.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              message ?? "Что-то пошло не так. Попробуйте снова.",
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
                child: const Text("Повторить"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
