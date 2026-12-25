import 'package:app/data/models/models.dart';
import 'package:app/features/app_detail/presentation/app_detail_formatters.dart';
import 'package:app/flutter.dart';

/// Full-width installation, update, progress, launch, uninstall, and error
/// recovery controls rendered inside the `AppDetailPage` header card.
class const AppDetailInstallSection({
  super.key,
  required final AppInstallStatus status,
  final AppBuild? activeBuild,
  final bool isUpdating = false,
  final bool hasPreviousInstalled = false,
  final bool needsUnknownSourcesPermission = false,
  final VoidCallback? onInstall,
  final VoidCallback? onCancel,
  final VoidCallback? onOpen,
  final VoidCallback? onUninstall,
  final VoidCallback? onDismissError,
  final VoidCallback? onOpenUnknownSourcesSettings,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    ButtonStyle buttonStyle({
      required ButtonColor color,
      ButtonSize size = .medium,
      Color? containerColor,
      Color? contentColor,
      Color? outlineColor,
    }) => LegacyThemeFactory.createButtonStyle(
      colorTheme: colorTheme,
      elevationTheme: elevationTheme,
      shapeTheme: shapeTheme,
      stateTheme: stateTheme,
      typescaleTheme: typescaleTheme,
      size: size,
      color: color,
      containerColor: containerColor,
      contentColor: contentColor,
      outlineColor: outlineColor,
      tapTargetSize: .shrinkWrap,
    );

    Widget buildProgressRow({
      required String leadingLabel,
      String? trailingLabel,
      required double? progress,
    }) => Flex.vertical(
      crossAxisAlignment: .stretch,
      spacing: 6.0,
      children: [
        Flex.horizontal(
          spacing: 8.0,
          children: [
            Flexible.tight(
              child: Text(
                leadingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            if (trailingLabel != null)
              Text(
                trailingLabel,
                style: typescaleTheme.labelMedium.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        LinearProgressIndicator(
          value: progress,
          color: colorTheme.primary,
          backgroundColor: colorTheme.surfaceContainerHighest,
        ),
      ],
    );

    Widget buildSplitActions({
      required String secondaryLabel,
      required VoidCallback? onSecondaryPressed,
      required String primaryLabel,
      required VoidCallback? onPrimaryPressed,
      ButtonColor primaryColor = .filled,
      Color? primaryContainerColor,
      Color? primaryContentColor,
    }) => Flex.horizontal(
      spacing: 12.0,
      children: [
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: OutlinedButton(
              style: buttonStyle(color: .outlined),
              onPressed: onSecondaryPressed,
              child: Text(secondaryLabel, textAlign: .center),
            ),
          ),
        ),
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: FilledButton(
              style: buttonStyle(
                color: primaryColor,
                containerColor: primaryContainerColor,
                contentColor: primaryContentColor,
              ),
              onPressed: onPrimaryPressed,
              child: Text(primaryLabel, textAlign: .center),
            ),
          ),
        ),
      ],
    );

    final totalBytes = activeBuild != null && activeBuild!.sizeInBytes > 0
        ? activeBuild!.sizeInBytes
        : null;

    return switch (status) {
      AppNotInstalled() => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled),
          onPressed: onInstall,
          child: Text(onInstall != null ? "Установить" : "Несовместимо"),
        ),
      ),
      AppDownloading(:final progress) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: progress != null
                ? "${isUpdating ? "Обновление" : "Скачивание"} · ${(progress * 100).round()}%"
                : (isUpdating ? "Обновление..." : "Скачивание..."),
            trailingLabel: switch ((progress, totalBytes)) {
              (final p?, final bytes?) =>
                "${formatBytes((bytes * p).round())} / ${formatBytes(bytes)}",
              (null, final bytes?) => formatBytes(bytes),
              _ => null,
            },
            progress: progress,
          ),
          buildSplitActions(
            secondaryLabel: "Отмена",
            onSecondaryPressed: onCancel,
            primaryLabel: "Открыть",
            onPrimaryPressed: null,
          ),
        ],
      ),
      AppDownloaded() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 8.0,
        children: [
          buildSplitActions(
            secondaryLabel: "Отмена",
            onSecondaryPressed: onCancel,
            primaryLabel: isUpdating ? "Обновить" : "Установить",
            onPrimaryPressed: onInstall,
          ),
          Text(
            isUpdating
                ? "Обновление скачано · Готово к установке"
                : "Скачано · Готово к установке",
            style: typescaleTheme.labelSmall.toTextStyle(
              color: colorTheme.onSurfaceVariant,
            ),
            textAlign: .center,
          ),
        ],
      ),
      AppInstalling() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: isUpdating ? "Обновление..." : "Установка...",
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Отмена",
            onSecondaryPressed: null,
            primaryLabel: "Открыть",
            onPrimaryPressed: null,
          ),
        ],
      ),
      AppInstalled(:final installedVersionName, :final installedVersionCode) =>
        () {
          final build = activeBuild;
          final hasUpdate =
              build != null &&
              installedVersionCode != null &&
              build.versionCode > installedVersionCode;
          return Flex.vertical(
            crossAxisAlignment: .stretch,
            spacing: 8.0,
            children: [
              buildSplitActions(
                secondaryLabel: "Удалить",
                onSecondaryPressed: onUninstall,
                primaryLabel: hasUpdate ? "Обновить" : "Открыть",
                onPrimaryPressed: hasUpdate ? onInstall : onOpen,
              ),
              Text(
                switch ((installedVersionName, hasUpdate, build?.versionName)) {
                  (final v?, true, final next?) =>
                    "Установлена v$v · Доступно обновление (v$next)",
                  (final v?, _, _) => "Установлена v$v",
                  (null, true, final next?) =>
                    "Установлено · Доступно обновление (v$next)",
                  _ => "Установлено",
                },
                style: typescaleTheme.labelSmall.toTextStyle(
                  color: colorTheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
            ],
          );
        }(),
      AppUninstalling() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(leadingLabel: "Удаление...", progress: null),
          buildSplitActions(
            secondaryLabel: "Удалить",
            onSecondaryPressed: null,
            primaryLabel: "Открыть",
            onPrimaryPressed: null,
          ),
        ],
      ),
      AppInstallFailed(:final message) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 10.0,
        children: [
          Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: shapeTheme.cornerMedium),
            color: colorTheme.errorContainer,
            child: Padding(
              padding: const .fromLTRB(12.0, 6.0, 4.0, 6.0),
              child: Flex.horizontal(
                spacing: 8.0,
                children: [
                  Icon(
                    MaterialSymbols.error_rounded,
                    size: 18.0,
                    opticalSize: 20.0,
                    color: colorTheme.onErrorContainer,
                  ),
                  Flexible.tight(
                    child: Text(
                      message,
                      style: typescaleTheme.bodySmall.toTextStyle(
                        color: colorTheme.onErrorContainer,
                      ),
                    ),
                  ),
                  SizedTouchTarget(
                    minimumSize: const .square(48.0),
                    child: IconButton(
                      style: LegacyThemeFactory.createIconButtonStyle(
                        colorTheme: colorTheme,
                        elevationTheme: elevationTheme,
                        shapeTheme: shapeTheme,
                        stateTheme: stateTheme,
                        color: .standard,
                        size: .extraSmall,
                        iconColor: colorTheme.onErrorContainer,
                        tapTargetSize: .shrinkWrap,
                      ),
                      tooltip: "Закрыть",
                      onPressed: onDismissError,
                      icon: const Icon(MaterialSymbols.close_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (needsUnknownSourcesPermission &&
              onOpenUnknownSourcesSettings != null)
            buildSplitActions(
              secondaryLabel: "Открыть настройки",
              onSecondaryPressed: onOpenUnknownSourcesSettings,
              primaryLabel: "Повторить",
              onPrimaryPressed: onInstall,
              primaryColor: .tonal,
              primaryContainerColor: colorTheme.errorContainer,
              primaryContentColor: colorTheme.onErrorContainer,
            )
          else if (hasPreviousInstalled)
            buildSplitActions(
              secondaryLabel: "Открыть",
              onSecondaryPressed: onOpen,
              primaryLabel: "Повторить",
              onPrimaryPressed: onInstall,
            )
          else
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: FilledButton(
                style: buttonStyle(
                  color: .tonal,
                  containerColor: colorTheme.errorContainer,
                  contentColor: colorTheme.onErrorContainer,
                ),
                onPressed: onInstall,
                child: const Text("Повторить"),
              ),
            ),
        ],
      ),
    };
  }
}
