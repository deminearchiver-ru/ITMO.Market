import 'package:app/flutter.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/view_models/view_models.dart';

class const InstallActionButton({super.key, 
  required final InstallViewState state,
  required final InstallActions actions,
  required final bool compact,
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
      ButtonSize size = .small,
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

    if (compact) {
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: switch (state) {
          InstallViewNotInstalled() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: actions.onInstall,
            child: Text(actions.onInstall != null ? "Install" : "Unavailable"),
          ),
          InstallViewPending() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: actions.onCancel,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          InstallViewDownloading(:final progress) => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: actions.onCancel,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2.0,
                    color: colorTheme.primary,
                  ),
                ),
                const Text("Cancel"),
              ],
            ),
          ),
          InstallViewInstalling() => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Installing"),
              ],
            ),
          ),
          InstallViewInstalled(hasUpdate: true) => FilledButton(
            style: buttonStyle(color: .tonal),
            onPressed: actions.onInstall,
            child: const Text("Update"),
          ),
          InstallViewInstalled() => FilledButton(
            style: buttonStyle(color: .filled),
            onPressed: actions.onOpen,
            child: const Text("Open"),
          ),
          InstallViewUninstalling() => OutlinedButton(
            style: buttonStyle(color: .outlined),
            onPressed: null,
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 6.0,
              children: [
                SizedBox.square(
                  dimension: 14.0,
                  child: CircularProgressIndicator(
                    value: null,
                    strokeWidth: 2.0,
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                const Text("Removing"),
              ],
            ),
          ),
          InstallViewFailed() => FilledButton(
            style: buttonStyle(
              color: .tonal,
              containerColor: colorTheme.errorContainer,
              contentColor: colorTheme.onErrorContainer,
            ),
            onPressed: actions.onInstall,
            child: const Text("Retry"),
          ),
        },
      );
    }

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
    }) => Flex.horizontal(
      spacing: 12.0,
      children: [
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: OutlinedButton(
              style: buttonStyle(color: .outlined, size: .medium),
              onPressed: onSecondaryPressed,
              child: Text(secondaryLabel),
            ),
          ),
        ),
        Flexible.tight(
          child: SizedTouchTarget(
            minimumSize: const .square(48.0),
            child: FilledButton(
              style: buttonStyle(color: .filled, size: .medium),
              onPressed: onPrimaryPressed,
              child: Text(primaryLabel),
            ),
          ),
        ),
      ],
    );

    return switch (state) {
      InstallViewNotInstalled() => SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: buttonStyle(color: .filled, size: .medium),
          onPressed: actions.onInstall,
          child: Text(actions.onInstall != null ? "Install" : "Not compatible"),
        ),
      ),
      InstallViewPending(:final totalBytes, :final isUpdate) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: isUpdate ? "Waiting to update..." : "Pending...",
            trailingLabel: totalBytes != null ? formatBytes(totalBytes) : null,
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: actions.onCancel,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      InstallViewDownloading(
        :final progress,
        :final totalBytes,
        :final isUpdate,
      ) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 12.0,
          children: [
            buildProgressRow(
              leadingLabel: progress != null
                  ? "${isUpdate ? "Updating" : "Downloading"} · ${(progress * 100).round()}%"
                  : (isUpdate ? "Updating..." : "Downloading..."),
              trailingLabel: switch ((progress, totalBytes)) {
                (final p?, final bytes?) =>
                  "${formatBytes((bytes * p).round())} / ${formatBytes(bytes)}",
                (null, final bytes?) => formatBytes(bytes),
                _ => null,
              },
              progress: progress,
            ),
            buildSplitActions(
              secondaryLabel: "Cancel",
              onSecondaryPressed: actions.onCancel,
              primaryLabel: "Open",
              onPrimaryPressed: null,
            ),
          ],
        ),
      InstallViewInstalling(:final isUpdate) => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(
            leadingLabel: isUpdate ? "Updating..." : "Installing...",
            progress: null,
          ),
          buildSplitActions(
            secondaryLabel: "Cancel",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      InstallViewInstalled(
        :final versionName,
        :final hasUpdate,
        :final updateVersionName,
      ) =>
        Flex.vertical(
          crossAxisAlignment: .stretch,
          spacing: 8.0,
          children: [
            buildSplitActions(
              secondaryLabel: "Uninstall",
              onSecondaryPressed: actions.onUninstall,
              primaryLabel: hasUpdate ? "Update" : "Open",
              onPrimaryPressed: hasUpdate ? actions.onInstall : actions.onOpen,
            ),
            Text(
              switch ((versionName, hasUpdate, updateVersionName)) {
                (final v?, true, final next?) =>
                  "Installed v$v · Update available (v$next)",
                (final v?, _, _) => "Installed v$v",
                (null, true, final next?) =>
                  "Installed · Update available (v$next)",
                _ => "Installed",
              },
              style: typescaleTheme.labelSmall.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
          ],
        ),
      InstallViewUninstalling() => Flex.vertical(
        crossAxisAlignment: .stretch,
        spacing: 12.0,
        children: [
          buildProgressRow(leadingLabel: "Uninstalling...", progress: null),
          buildSplitActions(
            secondaryLabel: "Uninstall",
            onSecondaryPressed: null,
            primaryLabel: "Open",
            onPrimaryPressed: null,
          ),
        ],
      ),
      InstallViewFailed(:final message, :final hasPreviousInstalled) =>
        Flex.vertical(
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
                        tooltip: "Dismiss",
                        onPressed: actions.onDismissError,
                        icon: const Icon(MaterialSymbols.close_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasPreviousInstalled)
              buildSplitActions(
                secondaryLabel: "Open",
                onSecondaryPressed: actions.onOpen,
                primaryLabel: "Try again",
                onPrimaryPressed: actions.onInstall,
              )
            else
              SizedTouchTarget(
                minimumSize: const .square(48.0),
                child: FilledButton(
                  style: buttonStyle(
                    color: .tonal,
                    size: .medium,
                    containerColor: colorTheme.errorContainer,
                    contentColor: colorTheme.onErrorContainer,
                  ),
                  onPressed: actions.onInstall,
                  child: const Text("Try again"),
                ),
              ),
          ],
        ),
    };
  }
}
