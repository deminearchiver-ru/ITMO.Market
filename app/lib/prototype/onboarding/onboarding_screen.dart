import 'dart:async';

import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/shared/shared.dart';
import 'package:app/prototype/store/store.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _ServerHealthStatus(final String label) {
  checking("Health: Checking"),
  healthy("Health: Healthy"),
  unhealthy("Health: Unhealthy"),
}

class const OnboardingScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      switch (PrototypeConfigScope.of(context).dataSource) {
        .poc => const _PocOnboardingScreen(),
        .backend => const _BackendOnboardingScreen(),
      };
}

class const _PocOnboardingScreen() extends StatefulWidget {
  @override
  State<_PocOnboardingScreen> createState() => _PocOnboardingScreenState();
}

class _PocOnboardingScreenState extends State<_PocOnboardingScreen> {
  _ServerHealthStatus _healthStatus = .checking;
  Timer? _healthTimer;

  @override
  void initState() {
    super.initState();
    _checkHealth();
  }

  @override
  void dispose() {
    _healthTimer?.cancel();
    super.dispose();
  }

  void _checkHealth() {
    _healthTimer?.cancel();
    setState(() => _healthStatus = .checking);
    _healthTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _healthStatus = .healthy);
      }
    });
  }

  void _setPreviewHealth(_ServerHealthStatus status) {
    _healthTimer?.cancel();
    setState(() => _healthStatus = status);
  }

  void _openStore(BuildContext context) {
    PrototypeConfigScope.read(context).markEnteredStore();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final switchAction = switchDataSourceMenuAction(context);
    final totalCount = _ServerHealthStatus.values.length + 1;

    return _OnboardingView(
      healthStatus: _healthStatus,
      onRetry: _checkHealth,
      onExplore: () => _openStore(context),
      trailingMenu: MenuAnchor(
        animated: true,
        style: LegacyThemeFactory.createMenuStyle(
          colorTheme: colorTheme,
          elevationTheme: elevationTheme,
          shapeTheme: shapeTheme,
        ),
        builder: (context, controller, child) => SizedTouchTarget(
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
            tooltip: "Preview server health",
            onPressed: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            icon: const MoreVertIcon(),
          ),
        ),
        menuChildren: [
          for (var i = 0; i < _ServerHealthStatus.values.length; i++)
            MenuItemButton(
              style: LegacyThemeFactory.createMenuButtonStyle(
                colorTheme: colorTheme,
                elevationTheme: elevationTheme,
                shapeTheme: shapeTheme,
                stateTheme: stateTheme,
                typescaleTheme: typescaleTheme,
                isFirst: i == 0,
                isLast: false,
                isSelected: _ServerHealthStatus.values[i] == _healthStatus,
              ),
              onPressed: () => _setPreviewHealth(_ServerHealthStatus.values[i]),
              leadingIcon: _ServerHealthStatus.values[i] == _healthStatus
                  ? const Icon(MaterialSymbols.check_rounded)
                  : const SizedBox.square(dimension: 24.0),
              child: Text(_ServerHealthStatus.values[i].label),
            ),
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: false,
              isLast: totalCount - 1 == _ServerHealthStatus.values.length,
            ),
            onPressed: switchAction.onPressed,
            leadingIcon: Icon(switchAction.icon),
            child: Text(switchAction.label),
          ),
        ],
      ),
    );
  }
}

class const _BackendOnboardingScreen() extends StatelessWidget {
  void _openStore(BuildContext context) {
    PrototypeConfigScope.read(context).markEnteredStore();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ServerHealthCubit, ServerHealthState>(
        builder: (context, state) {
          final healthStatus = switch (state.status) {
            .initial || .checking => _ServerHealthStatus.checking,
            .healthy => _ServerHealthStatus.healthy,
            .unhealthy => _ServerHealthStatus.unhealthy,
          };
          return _OnboardingView(
            healthStatus: healthStatus,
            errorDetail: state.error?.message,
            showServerUrlChip: true,
            onRetry: () =>
                unawaited(context.read<ServerHealthCubit>().checkHealth()),
            onExplore: () => _openStore(context),
            trailingMenu: ActionMenu(
              actions: [
                (
                  label: "Re-check server health",
                  icon: MaterialSymbols.refresh_rounded,
                  onPressed: () => unawaited(
                    context.read<ServerHealthCubit>().checkHealth(),
                  ),
                ),
                serverUrlMenuAction(context),
                switchDataSourceMenuAction(context),
              ],
            ),
          );
        },
      );
}

class const _OnboardingView({
  required final _ServerHealthStatus healthStatus,
  final String? errorDetail,
  final bool showServerUrlChip = false,
  required final VoidCallback onRetry,
  required final VoidCallback onExplore,
  required final Widget trailingMenu,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    final (
      statusColor,
      statusContentColor,
      statusText,
    ) = switch (healthStatus) {
      .checking => (
        colorTheme.surfaceContainerHigh,
        colorTheme.onSurfaceVariant,
        "Checking server status...",
      ),
      .healthy => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        "Server online",
      ),
      .unhealthy => (
        colorTheme.errorContainer,
        colorTheme.onErrorContainer,
        "Server unavailable",
      ),
    };

    return Scaffold(
      body: Padding(
        padding: .fromLTRB(
          padding.left + 24.0,
          padding.top + 8.0,
          padding.right + 24.0,
          padding.bottom + 24.0,
        ),
        child: Flex.vertical(
          crossAxisAlignment: .stretch,
          children: [
            Align.centerEnd(child: trailingMenu),
            const Flexible.tight(child: SizedBox.shrink()),
            Align.center(
              child: SizedBox.square(
                dimension: 96.0,
                child: Surface(
                  clipBehavior: .antiAlias,
                  shape: shapeTheme.applyCorner(
                    corner: shapeTheme.cornerExtraLarge,
                  ),
                  color: colorTheme.primaryContainer,
                  child: Align.center(
                    child: Icon(
                      MaterialSymbols.storefront_rounded,
                      size: 48.0,
                      opticalSize: 48.0,
                      color: colorTheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              "Welcome to ITMO.Market",
              style: typescaleTheme.headlineMediumEmphasized.toTextStyle(
                color: colorTheme.onSurface,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 12.0),
            Text(
              "Discover, download, and manage Android apps across Finance, "
              "Games, Government, Tools, and Transport.",
              style: typescaleTheme.bodyLarge.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            const SizedBox(height: 20.0),
            const Align.center(child: DataSourceSegmentedSwitch()),
            const SizedBox(height: 16.0),
            Align.center(
              child: Surface(
                clipBehavior: .antiAlias,
                shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
                color: statusColor,
                child: Padding(
                  padding: const .symmetric(horizontal: 14.0, vertical: 8.0),
                  child: Flex.horizontal(
                    mainAxisSize: .min,
                    spacing: 8.0,
                    children: [
                      switch (healthStatus) {
                        .checking => SizedBox.square(
                          dimension: 16.0,
                          child: CircularProgressIndicator(
                            value: null,
                            strokeWidth: 2.0,
                            color: statusContentColor,
                          ),
                        ),
                        .healthy => Icon(
                          MaterialSymbols.check_circle_rounded,
                          fill: 1.0,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                        .unhealthy => Icon(
                          MaterialSymbols.cloud_off_rounded,
                          size: 18.0,
                          opticalSize: 20.0,
                          color: statusContentColor,
                        ),
                      },
                      Text(
                        statusText,
                        style: typescaleTheme.labelLarge.toTextStyle(
                          color: statusContentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (errorDetail case final errorDetail?
                when healthStatus == .unhealthy) ...[
              const SizedBox(height: 8.0),
              Text(
                errorDetail,
                style: typescaleTheme.bodySmall.toTextStyle(
                  color: colorTheme.error,
                ),
                textAlign: .center,
                maxLines: 3,
                overflow: .ellipsis,
              ),
            ],
            if (showServerUrlChip) ...[
              const SizedBox(height: 12.0),
              const Align.center(child: ServerUrlChip()),
            ],
            const Flexible.tight(child: SizedBox.shrink()),
            SizedTouchTarget(
              minimumSize: const .square(48.0),
              child: switch (healthStatus) {
                .unhealthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .tonal,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: onRetry,
                  child: const Text("Retry Connection"),
                ),
                .checking || .healthy => FilledButton(
                  style: LegacyThemeFactory.createButtonStyle(
                    colorTheme: colorTheme,
                    elevationTheme: elevationTheme,
                    shapeTheme: shapeTheme,
                    stateTheme: stateTheme,
                    typescaleTheme: typescaleTheme,
                    size: .medium,
                    color: .filled,
                    tapTargetSize: .shrinkWrap,
                  ),
                  onPressed: healthStatus == .healthy ? onExplore : null,
                  child: const Text("Explore Apps"),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}
