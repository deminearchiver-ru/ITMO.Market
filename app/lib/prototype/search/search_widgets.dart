import 'package:app/flutter.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const SearchBarHeader({super.key, 
  required final TextEditingController controller,
  required final String hintText,
  required final bool showClearButton,
  required final ValueChanged<String> onChanged,
  required final ValueChanged<String> onSubmitted,
  required final VoidCallback onClear,
  required final Widget trailingMenu,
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
                  tooltip: "Back",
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
                        tooltip: "Clear search",
                        onPressed: onClear,
                        icon: const Icon(MaterialSymbols.clear_rounded),
                      ),
                    ),
                  trailingMenu,
                ],
              ),
            ),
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

class const RecentSearchesView({super.key, 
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
                    "Recent searches",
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
                    child: const Text("Clear all"),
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
                        tooltip: "Remove recent search",
                        onPressed: () => onRemoveQuery(recentQuery),
                        icon: const Icon(MaterialSymbols.close_rounded),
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

class const SearchSkeletonView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final placeholders = skeletonAppPlaceholders.take(4).toList();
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
              itemCount: placeholders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (context, index) => AppListItem(
                app: placeholders[index],
                installState: const InstallViewNotInstalled(),
                installActions: InstallActions.empty,
                isFirst: index == 0,
                isLast: index == placeholders.length - 1,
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
