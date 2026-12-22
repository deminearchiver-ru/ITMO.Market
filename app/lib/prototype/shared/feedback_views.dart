import 'package:app/flutter.dart';

class const PaginationFooter({super.key, 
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
        child: InlineErrorBanner(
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

class const InlineErrorBanner({super.key, 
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

class const ErrorStateView({super.key, 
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
