import 'dart:async';

import 'package:app/flutter.dart';
import 'package:app/prototype/config/config.dart';

enum ScreenState(final String label) {
  content("State: Content"),
  loading("State: Loading"),
  empty("State: Empty"),
  paginationError("State: Pagination error"),
  error("State: Error"),
}

typedef MenuAction = ({String label, IconData icon, VoidCallback onPressed});

MenuAction switchDataSourceMenuAction(BuildContext context) {
  final config = PrototypeConfigScope.read(context);
  return config.isBackend
      ? (
          label: "Switch to PoC Data",
          icon: MaterialSymbols.science_rounded,
          onPressed: () => config.setDataSource(.poc),
        )
      : (
          label: "Switch to Real Backend",
          icon: MaterialSymbols.cloud_rounded,
          onPressed: () => config.setDataSource(.backend),
        );
}

MenuAction serverUrlMenuAction(BuildContext context) => (
  label: "Server URL...",
  icon: MaterialSymbols.dns_rounded,
  onPressed: () => unawaited(showServerUrlDialog(context)),
);

class const ActionMenu({super.key, required final List<MenuAction> actions})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return MenuAnchor(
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
          tooltip: "More options",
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
        for (var i = 0; i < actions.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == actions.length - 1,
            ),
            onPressed: actions[i].onPressed,
            leadingIcon: Icon(actions[i].icon),
            child: Text(actions[i].label),
          ),
      ],
    );
  }
}

class const ScreenStateMenu({super.key, 
  required final ScreenState current,
  required final ValueChanged<ScreenState> onChanged,
  final List<ScreenState> states = const [.content, .loading, .error],
  final List<MenuAction> extraActions = const [],
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final totalCount = states.length + extraActions.length;

    return MenuAnchor(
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
          tooltip: "Preview screen state",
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
        for (var i = 0; i < states.length; i++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: i == 0,
              isLast: i == totalCount - 1,
              isSelected: states[i] == current,
            ),
            onPressed: () => onChanged(states[i]),
            leadingIcon: states[i] == current
                ? const Icon(MaterialSymbols.check_rounded)
                : const SizedBox.square(dimension: 24.0),
            child: Text(states[i].label),
          ),
        for (var j = 0; j < extraActions.length; j++)
          MenuItemButton(
            style: LegacyThemeFactory.createMenuButtonStyle(
              colorTheme: colorTheme,
              elevationTheme: elevationTheme,
              shapeTheme: shapeTheme,
              stateTheme: stateTheme,
              typescaleTheme: typescaleTheme,
              isFirst: states.isEmpty && j == 0,
              isLast: states.length + j == totalCount - 1,
            ),
            onPressed: extraActions[j].onPressed,
            leadingIcon: Icon(extraActions[j].icon),
            child: Text(extraActions[j].label),
          ),
      ],
    );
  }
}
