import 'package:app/flutter.dart';
import 'package:app/prototype/app_detail/app_detail_widgets.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const AppDetailContentSliver({super.key, 
  required final AppViewData app,
  required final InstallViewState installState,
  required final InstallActions installActions,
  required final List<PrototypeScreenshot> screenshots,
  required final List<AppBuildViewData> latestBuilds,
  required final AppBuildViewData? activeBuild,
  required final AppBuildViewData? recommendedBuild,
  required final bool isMetadataLoading,
  required final ValueChanged<AppBuildViewData> onSelectBuild,
  required final ValueChanged<int> onOpenScreenshot,
  required final List<Widget> similarAppCards,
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
                      AppIconTile(spec: app.icon, size: 76.0),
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
                            Text(
                              app.developer,
                              style: typescaleTheme.titleSmall.toTextStyle(
                                color: colorTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 6.0,
                              children: [
                                if (app.categoryName.isNotEmpty)
                                  MetaBadge(label: app.categoryName),
                                MetaBadge(label: app.ageRatingLabel),
                                if (activeBuild != null) ...[
                                  MetaBadge(
                                    label: "v${activeBuild.versionName}",
                                  ),
                                  MetaBadge(
                                    label: formatBytes(
                                      activeBuild.sizeInBytes,
                                    ),
                                  ),
                                  MetaBadge(label: activeBuild.architecture),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Skeleton.unite(
                    child: InstallActionButton(
                      state: installState,
                      actions: installActions,
                      compact: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (screenshots.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Screenshots",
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
              itemCount: screenshots.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) => ScreenshotPreviewCard(
                screenshot: screenshots[index],
                onTap: () => onOpenScreenshot(index),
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
                      "About this app",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    app.shortDescription,
                    style: typescaleTheme.bodyLarge.toTextStyle(
                      color: colorTheme.onSurface,
                    ),
                  ),
                  Text(
                    app.fullDescription,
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
                spacing: 10.0,
                children: [
                  Skeleton.keep(
                    child: Text(
                      "App info & builds",
                      style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                        color: colorTheme.onSurface,
                      ),
                    ),
                  ),
                  DetailInfoRow(label: "Package", value: app.packageName),
                  if (app.categoryName.isNotEmpty)
                    DetailInfoRow(label: "Category", value: app.categoryName),
                  DetailInfoRow(
                    label: "Age rating",
                    value: app.ageRatingLabel,
                  ),
                  if (activeBuild != null) ...[
                    DetailInfoRow(
                      label: "Version",
                      value:
                          "${activeBuild.versionName} (${activeBuild.versionCode})",
                    ),
                    DetailInfoRow(
                      label: "Architecture",
                      value: activeBuild.architecture,
                    ),
                    DetailInfoRow(
                      label: "APK file",
                      value: activeBuild.fileName,
                    ),
                    DetailInfoRow(
                      label: "Download size",
                      value: formatBytes(activeBuild.sizeInBytes),
                    ),
                    DetailInfoRow(
                      label: "Released",
                      value: formatReleaseDate(activeBuild.createdAt),
                    ),
                  ] else if (!isMetadataLoading)
                    Text(
                      "No compatible APK builds available for this device.",
                      style: typescaleTheme.bodyMedium.toTextStyle(
                        color: colorTheme.error,
                      ),
                    ),
                  if (latestBuilds.length > 1 ||
                      (activeBuild == null && latestBuilds.isNotEmpty)) ...[
                    const SizedBox(height: 4.0),
                    Skeleton.keep(
                      child: Text(
                        "Available architectures",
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
                              onPressed: () => onSelectBuild(build),
                              child: Text(
                                build.id == recommendedBuild?.id
                                    ? "${build.architecture} (Recommended)"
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
        if (similarAppCards.isNotEmpty) ...[
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              0.0,
              padding.right + 16.0,
              12.0,
            ),
            child: Skeleton.keep(
              child: Text(
                "Similar apps",
                style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                  color: colorTheme.onSurface,
                ),
              ),
            ),
          ),
          Padding(
            padding: .only(bottom: padding.bottom + 24.0),
            child: SizedBox(
              height: 196.0,
              child: ListView.separated(
                scrollDirection: .horizontal,
                padding: .fromLTRB(
                  padding.left + 8.0,
                  0.0,
                  padding.right + 8.0,
                  0.0,
                ),
                itemCount: similarAppCards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8.0),
                itemBuilder: (_, index) => similarAppCards[index],
              ),
            ),
          ),
        ] else
          SizedBox(height: padding.bottom + 8.0),
      ],
    );
  }
}
