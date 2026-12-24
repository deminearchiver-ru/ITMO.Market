import 'package:app/data/models/models.dart';
import 'package:app/flutter.dart';

/// Placeholder items rendered beneath `SliverSkeletonizer` during the initial
/// load of the apps feed.
const List<AppInfo> skeletonApps = [
  AppInfo(
    id: "skeleton-0",
    name: "my.itmo",
    shortDescription: "Официальное приложение для студентов Университета ИТМО.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton0",
  ),
  AppInfo(
    id: "skeleton-1",
    name: "Навигатор ITMO.Map",
    shortDescription: "Карта кампусов и поиск аудиторий.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton1",
  ),
  AppInfo(
    id: "skeleton-2",
    name: "Расписание",
    shortDescription: "Расписание занятий и уведомления об экзаменах.",
    fullDescription: "",
    ageRating: 6,
    categoryId: "skeleton-cat",
    developer: "ITMO Dev Team",
    packageName: "ru.itmo.skeleton2",
  ),
  AppInfo(
    id: "skeleton-3",
    name: "Библиотека ИТМО",
    shortDescription: "Поиск и бронирование книг в библиотеках университета.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton3",
  ),
  AppInfo(
    id: "skeleton-4",
    name: "События кампуса",
    shortDescription: "Студенческие клубы, хакатоны и новости университета.",
    fullDescription: "",
    ageRating: 12,
    categoryId: "skeleton-cat",
    developer: "Сообщество ИТМО",
    packageName: "ru.itmo.skeleton4",
  ),
  AppInfo(
    id: "skeleton-5",
    name: "Спорт-трекер",
    shortDescription: "Запись на тренировки и учёт баллов по физкультуре.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Кронверкские барсы",
    packageName: "ru.itmo.skeleton5",
  ),
];

class const CategoryFilterChip({
  super.key,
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

class const AppsPaginationFooter({
  super.key,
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
              "Загрузка приложений...",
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
        padding: const .all(8.0),
        child: AppsInlineErrorBanner(
          message: errorMessage ?? "Не удалось загрузить больше приложений.",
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
            child: const Text("Загрузить ещё"),
          ),
        ),
      ),
    );
  }
}

class const AppsInlineErrorBanner({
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

class const AppsErrorStateView({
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
              "Не удалось загрузить приложения",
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

class const AppsEmptyStateView({
  super.key,
  final String message = "Приложения не найдены.",
  final VoidCallback? onResetFilter,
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
            Text(
              message,
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            if (onResetFilter case final onResetFilter?)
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
                  onPressed: onResetFilter,
                  child: const Text("Показать все приложения"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
