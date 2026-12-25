import 'package:app/data/data.dart';
import 'package:app/features/install/install.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

const List<AppInfo> _skeletonSearchApps = [
  AppInfo(
    id: "search-skeleton-0",
    name: "my.itmo",
    shortDescription: "Официальное приложение для студентов Университета ИТМО.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton0",
  ),
  AppInfo(
    id: "search-skeleton-1",
    name: "Навигатор ITMO.Map",
    shortDescription: "Карта кампусов и поиск аудиторий.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton1",
  ),
  AppInfo(
    id: "search-skeleton-2",
    name: "Расписание",
    shortDescription: "Расписание занятий и уведомления об экзаменах.",
    fullDescription: "",
    ageRating: 6,
    categoryId: "skeleton-cat",
    developer: "ITMO Dev Team",
    packageName: "ru.itmo.skeleton2",
  ),
  AppInfo(
    id: "search-skeleton-3",
    name: "Библиотека ИТМО",
    shortDescription: "Поиск и бронирование книг в библиотеках университета.",
    fullDescription: "",
    ageRating: 0,
    categoryId: "skeleton-cat",
    developer: "Университет ИТМО",
    packageName: "ru.itmo.skeleton3",
  ),
];

/// Expanded M3 search bar header matching the prototype design:
/// `surfaceContainerHigh` pill container with 12dp horizontal padding.
class const SearchBarHeader({
  super.key,
  required final TextEditingController controller,
  required final String hintText,
  required final bool showClearButton,
  required final ValueChanged<String> onChanged,
  required final ValueChanged<String> onSubmitted,
  required final VoidCallback onClear,
  final Widget? trailing,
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
                  tooltip: "Назад",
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
            if (showClearButton || trailing != null)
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
                          tooltip: "Очистить поиск",
                          onPressed: onClear,
                          icon: const Icon(MaterialSymbols.clear_rounded),
                        ),
                      ),
                    ?trailing,
                  ],
                ),
              )
            else
              const SizedBox(width: 16.0),
          ],
        ),
      ),
    );
  }
}

class const SearchPromptEmptyView({super.key, required final String message})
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

class const RecentSearchesView({
  super.key,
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
                    "Недавние запросы",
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
                    child: const Text("Очистить все"),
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
                        tooltip: "Удалить запрос",
                        onPressed: () => onRemoveQuery(recentQuery),
                        icon: const CloseIcon(),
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

class const SearchResultListItem({
  super.key,
  required final AppInfo app,
  required final String categoryName,
  final Uri? iconUri,
  final bool isFirst = false,
  final bool isLast = false,
  final bool interactive = true,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final (status, isUpdating) = interactive
        ? context.select<AppInstallBloc, (AppInstallStatus, bool)>(
            (bloc) => (
              bloc.state.statusOf(app.packageName),
              bloc.state.isUpdating(app.packageName),
            ),
          )
        : (const AppInstallStatus.notInstalled(), false);

    final (subtitleText, subtitleColor) = switch (status) {
      AppDownloading(:final progress) => (
        progress != null
            ? "${isUpdating ? "Обновление" : "Скачивание"} · ${(progress * 100).round()}%"
            : (isUpdating ? "Обновление..." : "Скачивание..."),
        colorTheme.primary,
      ),
      AppDownloaded() => (
        isUpdating ? "Обновление готово к установке" : "Готово к установке",
        colorTheme.primary,
      ),
      AppInstalling() => (
        isUpdating ? "Обновление..." : "Установка...",
        colorTheme.primary,
      ),
      AppUninstalling() => ("Удаление...", colorTheme.onSurfaceVariant),
      AppInstallFailed() => ("Ошибка установки", colorTheme.error),
      AppNotInstalled() ||
      AppInstalled() => (app.shortDescription, colorTheme.onSurfaceVariant),
    };

    final metaLabel = categoryName.isNotEmpty
        ? "$categoryName · ${app.ageRatingLabel}"
        : app.ageRatingLabel;

    final fallbackIcon = Align.center(
      child: Icon(
        MaterialSymbols.android_rounded,
        size: 28.0,
        opticalSize: 28.0,
        color: colorTheme.onSurfaceVariant,
      ),
    );

    return ListItemContainer(
      isFirst: isFirst,
      isLast: isLast,
      child: ListItemInteraction(
        onTap: onTap,
        child: ListItemLayout(
          leading: Skeleton.unite(
            child: SizedBox.square(
              dimension: 56.0,
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerMedium),
                color: colorTheme.surfaceContainerHigh,
                child: iconUri != null
                    ? Image.network(
                        iconUri.toString(),
                        width: 56.0,
                        height: 56.0,
                        fit: .cover,
                        loadingBuilder: (_, child, progress) =>
                            progress == null ? child : fallbackIcon,
                        errorBuilder: (_, _, _) => fallbackIcon,
                      )
                    : fallbackIcon,
              ),
            ),
          ),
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
            child: switch (status) {
              AppDownloading() ||
              AppInstalling() ||
              AppUninstalling() => const _SearchItemLoadingIndicator(
                size: 24.0,
              ),
              AppInstalled() => SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: IconButton(
                  style: LegacyThemeFactory.createIconButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    size: .small,
                    color: .filled,
                    width: .narrow,
                    tapTargetSize: .shrinkWrap,
                  ),
                  tooltip: "Открыть",
                  onPressed: () => context.read<AppInstallBloc>().add(
                    AppInstallOpenRequested(
                      packageName: app.packageName,
                      appName: app.name,
                    ),
                  ),
                  icon: const Icon(MaterialSymbols.open_in_new_rounded),
                ),
              ),
              AppNotInstalled() ||
              AppDownloaded() ||
              AppInstallFailed() => const ChevronForwardIcon(),
            },
          ),
        ),
      ),
    );
  }
}

class const _SearchItemLoadingIndicator({final double? size})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final size = this.size ?? iconTheme.size;
    final color = iconTheme.color;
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

class const SearchSkeletonView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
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
              itemCount: _skeletonSearchApps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (context, index) => SearchResultListItem(
                app: _skeletonSearchApps[index],
                categoryName: "Образование",
                isFirst: index == 0,
                isLast: index == _skeletonSearchApps.length - 1,
                interactive: false,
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

class const SearchErrorStateView({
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
              "Не удалось загрузить данные",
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

class const SearchPaginationFooter({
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
        child: Surface(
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
                    errorMessage ?? "Не удалось загрузить больше приложений.",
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
                    onPressed: onLoadMore,
                    child: const Text("Повторить"),
                  ),
                ),
              ],
            ),
          ),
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
