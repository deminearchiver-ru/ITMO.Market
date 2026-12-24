import 'dart:math' as math;

import 'package:app/flutter.dart';

class SettingsPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _AppBar(
            containerColor: colorTheme.surfaceContainer,
            scrolledUnderContainerColor: colorTheme.surfaceContainerHighest,
            title: Text("Настройки"),
            subtitle: Text("consectetur adipiscing elit"),
          ),
          SliverList.builder(
            itemBuilder: (context, index) =>
                ListItemLayout(label: Text("AAAaaaa")),
          ),
        ],
      ),
    );
  }
}

const Curve _kCollapsedAlphaCurve = Cubic(0.8, 0.0, 0.8, 0.15);
const Curve _kFastOutLinearInCurve = Cubic(0.4, 0.0, 1.0, 1.0);

class const _AppBar({
  super.key,
  final Color? containerColor,
  final Color? scrolledUnderContainerColor,
  required final Widget title,
  final Widget? subtitle,
  final Widget? bottom,
}) extends StatefulWidget {
  @override
  State<_AppBar> createState() => _AppBarState();
}

class _AppBarState extends State<_AppBar> {
  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final subtitle = widget.subtitle;
    final bottom = widget.bottom;

    final padding = MediaQuery.paddingOf(context);
    final colorTheme = ColorTheme.of(context);

    final expandedContainerColor = widget.containerColor ?? colorTheme.surface;
    final collapsedContainerColor =
        widget.scrolledUnderContainerColor ?? colorTheme.surfaceContainer;

    const collapsedHeight = 64.0;
    const expandedPadding = EdgeInsetsGeometry.fromLTRB(16.0, 0.0, 16.0, 12.0);

    final Widget collapsedHeader = AppBarRowContent.small(
      title: title,
      subtitle: subtitle,
    );
    final Widget expandedHeader = AppBarRowContent.largeFlexible(
      title: title,
      subtitle: subtitle,
    );

    final Widget collapsedPrototype = Padding(
      padding: .only(top: padding.top),
      child: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          const SizedBox(width: .infinity, height: collapsedHeight),
          ?bottom,
        ],
      ),
    );
    final Widget expandedPrototype = Padding(
      padding: .only(top: padding.top),
      child: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          const SizedBox(width: .infinity, height: collapsedHeight),
          Padding(padding: expandedPadding, child: expandedHeader),
          ?bottom,
        ],
      ),
    );
    return SliverDynamicPersistentHeaderBuilder(
      pinned: true,
      minExtentPrototype: collapsedPrototype,
      maxExtentPrototype: expandedPrototype,
      builder: (context, geometry) {
        assert(geometry.minExtent != geometry.maxExtent);
        final currentExtent = math.max(
          geometry.minExtent,
          geometry.maxExtent - geometry.shrinkOffset,
        );
        final expandedFraction = clampDouble(
          (currentExtent - geometry.minExtent) /
              (geometry.maxExtent - geometry.minExtent),
          0.0,
          1.0,
        );
        final collapsedFraction = 1.0 - expandedFraction;
        final containerColor = Color.lerp(
          expandedContainerColor,
          collapsedContainerColor,
          _kFastOutLinearInCurve.transform(collapsedFraction),
        )!;
        return SizedBox.expand(
          child: Flex.vertical(
            crossAxisAlignment: .stretch,
            children: [
              Surface(
                clipBehavior: .none,
                color: containerColor,
                child: Padding(
                  padding: .only(top: padding.top),
                  child: Flex.vertical(
                    crossAxisAlignment: .stretch,
                    children: [
                      SizedBox(
                        width: .infinity,
                        height: collapsedHeight,
                        child: Opacity(
                          opacity: _kCollapsedAlphaCurve.transform(
                            collapsedFraction,
                          ),
                          child: collapsedHeader,
                        ),
                      ),
                      ClipRect(
                        child: Align.bottomCenter(
                          widthFactor: 1.0,
                          heightFactor: expandedFraction,
                          child: SizedBox(
                            width: .infinity,
                            child: Padding(
                              padding: expandedPadding,
                              child: expandedHeader,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ?bottom,
            ],
          ),
        );
      },
    );
  }
}

enum AppBarSize { small, mediumFlexible, largeFlexible }

class AppBarRowContent extends StatelessWidget {
  const new small({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    required this.title,
    this.subtitle,
  }) : _size = .small;

  const new mediumFlexible({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    required this.title,
    this.subtitle,
  }) : _size = .mediumFlexible;

  const new largeFlexible({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    required this.title,
    this.subtitle,
  }) : _size = .largeFlexible;

  final AppBarSize _size;

  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final Widget title;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final subtitle = this.subtitle;

    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final titleTextColor = colorTheme.onSurface;
    final subtitleTextColor = colorTheme.onSurfaceVariant;
    final titleTextStyle =
        this.titleTextStyle ??
        switch (_size) {
          .small => typescaleTheme.titleLarge,
          .mediumFlexible => typescaleTheme.headlineMedium,
          .largeFlexible => typescaleTheme.displaySmall,
        }.toTextStyle(color: titleTextColor);
    final subtitleTextStyle =
        this.subtitleTextStyle ??
        switch (_size) {
          .small => typescaleTheme.labelMedium,
          .mediumFlexible => typescaleTheme.labelLarge,
          .largeFlexible => typescaleTheme.titleMedium,
        }.toTextStyle(color: subtitleTextColor);
    final titleSubtitleSpace = switch (_size) {
      .small => 0.0,
      .mediumFlexible => 4.0,
      .largeFlexible => 8.0,
    };

    return Flex.vertical(
      spacing: titleSubtitleSpace,
      mainAxisAlignment: .center,
      crossAxisAlignment: .stretch,
      children: [
        DefaultTextStyle(
          style: titleTextStyle,
          softWrap: true,
          maxLines: _size == .small
              ? subtitle != null
                    ? 1
                    : 2
              : null,
          overflow: .ellipsis,
          child: title,
        ),
        if (subtitle != null)
          DefaultTextStyle(
            style: subtitleTextStyle,
            softWrap: true,
            maxLines: _size == .small ? 1 : null,
            overflow: .ellipsis,
            child: subtitle,
          ),
      ],
    );
  }
}
