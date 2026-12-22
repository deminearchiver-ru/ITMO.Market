import 'dart:async';

import 'package:app/flutter.dart';
import 'package:app/prototype/config/prototype_config.dart';
import 'package:app/prototype/shared/category_filter_chip.dart';

class const DataSourceSegmentedSwitch({super.key, final bool compact = false})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = PrototypeConfigScope.of(context);
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    Widget buildSegment({
      required PrototypeDataSource value,
      required String label,
      required IconData icon,
    }) {
      final selected = config.dataSource == value;
      return SizedTouchTarget(
        minimumSize: const .square(48.0),
        child: FilledButton(
          style: LegacyThemeFactory.createButtonStyle(
            colorTheme: colorTheme,
            elevationTheme: elevationTheme,
            shapeTheme: shapeTheme,
            stateTheme: stateTheme,
            typescaleTheme: typescaleTheme,
            size: compact ? .extraSmall : .small,
            shape: .round,
            color: selected ? .filled : .text,
            containerColor: selected ? colorTheme.primary : Colors.transparent,
            contentColor: selected
                ? colorTheme.onPrimary
                : colorTheme.onSurfaceVariant,
            tapTargetSize: .shrinkWrap,
          ),
          onPressed: () => config.setDataSource(value),
          child: Flex.horizontal(
            mainAxisSize: .min,
            spacing: 6.0,
            children: [Icon(icon, size: 18.0, opticalSize: 20.0), Text(label)],
          ),
        ),
      );
    }

    return Surface(
      clipBehavior: .antiAlias,
      shape: shapeTheme.applyCorner(corner: shapeTheme.cornerFull),
      color: colorTheme.surfaceContainerHigh,
      child: Padding(
        padding: const .all(4.0),
        child: Flex.horizontal(
          mainAxisSize: .min,
          spacing: 4.0,
          children: [
            buildSegment(
              value: .poc,
              label: compact ? "PoC" : "PoC Data",
              icon: MaterialSymbols.science_rounded,
            ),
            buildSegment(
              value: .backend,
              label: compact ? "Backend" : "Real Backend",
              icon: MaterialSymbols.cloud_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class const ServerUrlChip({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = PrototypeConfigScope.of(context);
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
          color: .tonal,
          containerColor: colorTheme.surfaceContainerHigh,
          contentColor: colorTheme.onSurfaceVariant,
          tapTargetSize: .shrinkWrap,
        ),
        onPressed: () => unawaited(showServerUrlDialog(context)),
        child: Flex.horizontal(
          mainAxisSize: .min,
          spacing: 6.0,
          children: [
            const Icon(
              MaterialSymbols.dns_rounded,
              size: 16.0,
              opticalSize: 20.0,
            ),
            Flexible.loose(
              child: Text(
                config.backendBaseUri.authority,
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
            const Icon(
              MaterialSymbols.edit_rounded,
              size: 14.0,
              opticalSize: 20.0,
            ),
          ],
        ),
      ),
    );
  }
}

class const DataSourceBar({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final config = PrototypeConfigScope.of(context);
    final padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: .fromLTRB(padding.left + 12.0, 6.0, padding.right + 12.0, 2.0),
      child: Flex.horizontal(
        spacing: 8.0,
        crossAxisAlignment: .center,
        children: [
          const DataSourceSegmentedSwitch(compact: true),
          const Flexible.tight(child: SizedBox.shrink()),
          if (config.isBackend) const Flexible.loose(child: ServerUrlChip()),
        ],
      ),
    );
  }
}

Future<void> showServerUrlDialog(BuildContext context) async {
  final config = PrototypeConfigScope.read(context);
  final nextUri = await showDialog<Uri>(
    context: context,
    builder: (dialogContext) =>
        _ServerUrlDialog(initialUri: config.backendBaseUri),
  );
  if (nextUri != null) {
    config.setBackendBaseUri(nextUri);
  }
}

class _ServerUrlDialog extends StatefulWidget {
  const new({required this.initialUri});

  final Uri initialUri;

  @override
  State<_ServerUrlDialog> createState() => _ServerUrlDialogState();
}

class _ServerUrlDialogState extends State<_ServerUrlDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: formatDisplayUri(widget.initialUri),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyPreset(String url) {
    _controller
      ..text = url
      ..selection = TextSelection.collapsed(offset: url.length);
    if (_errorText != null) {
      setState(() => _errorText = null);
    }
  }

  void _submit() {
    final parsed = tryParseBackendBaseUri(_controller.text);
    if (parsed == null) {
      setState(
        () => _errorText = "Enter a valid http:// or https:// URL with a host.",
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const .symmetric(horizontal: 24.0, vertical: 24.0),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420.0),
        child: Surface(
          clipBehavior: .antiAlias,
          shape: shapeTheme.applyCorner(corner: shapeTheme.cornerExtraLarge),
          color: colorTheme.surfaceContainerHigh,
          child: Padding(
            padding: const .all(24.0),
            child: Flex.vertical(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              spacing: 16.0,
              children: [
                Text(
                  "Backend server URL",
                  style: typescaleTheme.headlineSmall.toTextStyle(
                    color: colorTheme.onSurface,
                  ),
                ),
                Text(
                  "Point the prototype to a running ITMO.Market FastAPI server.",
                  style: typescaleTheme.bodyMedium.toTextStyle(
                    color: colorTheme.onSurfaceVariant,
                  ),
                ),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: .url,
                  textInputAction: .done,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: "Base URL",
                    hintText: "http://127.0.0.1:8000",
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    final current = value.text.trim();
                    return Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        CategoryFilterChip(
                          label: "Emulator (10.0.2.2:8000)",
                          selected: current == "http://10.0.2.2:8000",
                          onPressed: () => _applyPreset("http://10.0.2.2:8000"),
                        ),
                        CategoryFilterChip(
                          label: "Localhost (127.0.0.1:8000)",
                          selected: current == "http://127.0.0.1:8000",
                          onPressed: () =>
                              _applyPreset("http://127.0.0.1:8000"),
                        ),
                      ],
                    );
                  },
                ),
                Flex.horizontal(
                  mainAxisAlignment: .end,
                  spacing: 8.0,
                  children: [
                    SizedTouchTarget(
                      minimumSize: const .square(48.0),
                      child: TextButton(
                        style: LegacyThemeFactory.createButtonStyle(
                          colorTheme: colorTheme,
                          elevationTheme: elevationTheme,
                          shapeTheme: shapeTheme,
                          stateTheme: stateTheme,
                          typescaleTheme: typescaleTheme,
                          size: .small,
                          color: .text,
                          tapTargetSize: .shrinkWrap,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text("Cancel"),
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
                          size: .small,
                          color: .filled,
                          tapTargetSize: .shrinkWrap,
                        ),
                        onPressed: _submit,
                        child: const Text("Save"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
