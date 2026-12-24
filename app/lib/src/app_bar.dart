import 'dart:math' as math;

import 'package:app/flutter.dart';

const Curve _kCollapsedAlphaCurve = Cubic(0.8, 0.0, 0.8, 0.15);
const Curve _kFastOutLinearInCurve = Cubic(0.4, 0.0, 1.0, 1.0);

/// Size variants for [SliverAppBar] and [AppBarRowContent].
enum AppBarSize { small, mediumFlexible, largeFlexible }

/// Shared Material 3 Expressive pinned/collapsible sliver app bar backed by
/// [SliverDynamicPersistentHeaderBuilder].
class SliverAppBar extends StatefulWidget {
  const new small({
    super.key,
    this.pinned = true,
    this.floating = false,
    this.centerTitle = false,
    this.containerColor,
    this.scrolledUnderContainerColor,
    this.leading,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.bottom,
    this.collapsedTitleTextStyle,
    this.collapsedSubtitleTextStyle,
  }) : _size = .small,
       expandedTitleTextStyle = null,
       expandedSubtitleTextStyle = null;

  const new mediumFlexible({
    super.key,
    this.pinned = true,
    this.floating = false,
    this.centerTitle = false,
    this.containerColor,
    this.scrolledUnderContainerColor,
    this.leading,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.bottom,
    this.collapsedTitleTextStyle,
    this.collapsedSubtitleTextStyle,
    this.expandedTitleTextStyle,
    this.expandedSubtitleTextStyle,
  }) : _size = .mediumFlexible;

  const new largeFlexible({
    super.key,
    this.pinned = true,
    this.floating = false,
    this.centerTitle = false,
    this.containerColor,
    this.scrolledUnderContainerColor,
    this.leading,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.bottom,
    this.collapsedTitleTextStyle,
    this.collapsedSubtitleTextStyle,
    this.expandedTitleTextStyle,
    this.expandedSubtitleTextStyle,
  }) : _size = .largeFlexible;

  final AppBarSize _size;
  final bool pinned;
  final bool floating;
  final bool centerTitle;
  final Color? containerColor;
  final Color? scrolledUnderContainerColor;
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final List<Widget> actions;
  final Widget? bottom;
  final TextStyle? collapsedTitleTextStyle;
  final TextStyle? collapsedSubtitleTextStyle;
  final TextStyle? expandedTitleTextStyle;
  final TextStyle? expandedSubtitleTextStyle;

  @override
  State<SliverAppBar> createState() => _SliverAppBarState();
}

class _SliverAppBarState extends State<SliverAppBar> {
  static const _collapsedHeight = 64.0;

  Widget _buildTopRow({
    required EdgeInsets padding,
    required Widget titleWidget,
  }) {
    final leading = widget.leading;
    final actions = widget.actions;

    final Widget? leadingSlot = leading != null
        ? Padding(
            padding: const .only(left: 8.0, right: 8.0),
            child: leading,
          )
        : null;

    final Widget? trailingSlot = actions.isNotEmpty
        ? Padding(
            padding: const .only(left: 8.0, right: 8.0),
            child: Flex.horizontal(
              mainAxisSize: .min,
              spacing: 4.0,
              children: actions,
            ),
          )
        : null;

    return Padding(
      padding: .only(left: padding.left, right: padding.right),
      child: SizedBox(
        width: .infinity,
        height: _collapsedHeight,
        child: widget.centerTitle
            ? AppBarRowLayout(
                leading: leadingSlot,
                middle: Padding(
                  padding: const .symmetric(horizontal: 8.0),
                  child: titleWidget,
                ),
                trailing: trailingSlot,
              )
            : Flex.horizontal(
                children: [
                  if (leadingSlot != null)
                    leadingSlot
                  else
                    const SizedBox(width: 16.0),
                  Flexible.tight(child: titleWidget),
                  if (trailingSlot != null)
                    trailingSlot
                  else
                    const SizedBox(width: 16.0),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final subtitle = widget.subtitle;
    final bottom = widget.bottom;
    final size = widget._size;

    final padding = MediaQuery.paddingOf(context);
    final colorTheme = ColorTheme.of(context);

    final expandedContainerColor =
        widget.containerColor ?? colorTheme.surfaceContainer;
    final collapsedContainerColor =
        widget.scrolledUnderContainerColor ?? colorTheme.surfaceContainerHigh;

    final expandedPadding = EdgeInsets.fromLTRB(
      padding.left + 16.0,
      0.0,
      padding.right + 16.0,
      12.0,
    );

    final Widget collapsedHeader = AppBarRowContent.small(
      titleTextStyle: widget.collapsedTitleTextStyle,
      subtitleTextStyle: widget.collapsedSubtitleTextStyle,
      textAlign: widget.centerTitle ? .center : .start,
      title: title,
      subtitle: subtitle,
    );

    final Widget collapsedPrototype = Padding(
      padding: .only(top: padding.top),
      child: Flex.vertical(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          const SizedBox(width: .infinity, height: _collapsedHeight),
          ?bottom,
        ],
      ),
    );

    if (size == .small) {
      return SliverDynamicPersistentHeaderBuilder(
        pinned: widget.pinned,
        floating: widget.floating,
        minExtentPrototype: collapsedPrototype,
        maxExtentPrototype: collapsedPrototype,
        builder: (context, geometry) {
          final containerColor = geometry.overlapsContent
              ? collapsedContainerColor
              : expandedContainerColor;
          return SizedBox.expand(
            child: Surface(
              clipBehavior: .none,
              color: containerColor,
              child: Padding(
                padding: .only(top: padding.top),
                child: Flex.vertical(
                  crossAxisAlignment: .stretch,
                  children: [
                    _buildTopRow(padding: padding, titleWidget: collapsedHeader),
                    ?bottom,
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    final Widget expandedHeader = switch (size) {
      .mediumFlexible => AppBarRowContent.mediumFlexible(
        titleTextStyle: widget.expandedTitleTextStyle,
        subtitleTextStyle: widget.expandedSubtitleTextStyle,
        title: title,
        subtitle: subtitle,
      ),
      .largeFlexible => AppBarRowContent.largeFlexible(
        titleTextStyle: widget.expandedTitleTextStyle,
        subtitleTextStyle: widget.expandedSubtitleTextStyle,
        title: title,
        subtitle: subtitle,
      ),
      .small => collapsedHeader,
    };

    final Widget expandedPrototype = Padding(
      padding: .only(top: padding.top),
      child: Flex.vertical(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          const SizedBox(width: .infinity, height: _collapsedHeight),
          Padding(padding: expandedPadding, child: expandedHeader),
          ?bottom,
        ],
      ),
    );

    return SliverDynamicPersistentHeaderBuilder(
      pinned: widget.pinned,
      floating: widget.floating,
      minExtentPrototype: collapsedPrototype,
      maxExtentPrototype: expandedPrototype,
      builder: (context, geometry) {
        final currentExtent = math.max(
          geometry.minExtent,
          geometry.maxExtent - geometry.shrinkOffset,
        );
        final span = geometry.maxExtent - geometry.minExtent;
        final expandedFraction = span > 0.0
            ? clampDouble((currentExtent - geometry.minExtent) / span, 0.0, 1.0)
            : 0.0;
        final collapsedFraction = 1.0 - expandedFraction;
        final colorFraction = geometry.overlapsContent
            ? 1.0
            : _kFastOutLinearInCurve.transform(collapsedFraction);
        final containerColor = Color.lerp(
          expandedContainerColor,
          collapsedContainerColor,
          colorFraction,
        )!;
        return SizedBox.expand(
          child: Surface(
            clipBehavior: .none,
            color: containerColor,
            child: Padding(
              padding: .only(top: padding.top),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  _buildTopRow(
                    padding: padding,
                    titleWidget: Opacity(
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
                  ?bottom,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Title and optional subtitle typography layout for [SliverAppBar].
class AppBarRowContent extends StatelessWidget {
  const new small({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.textAlign = .start,
    required this.title,
    this.subtitle,
  }) : _size = .small;

  const new mediumFlexible({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.textAlign = .start,
    required this.title,
    this.subtitle,
  }) : _size = .mediumFlexible;

  const new largeFlexible({
    super.key,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.textAlign = .start,
    required this.title,
    this.subtitle,
  }) : _size = .largeFlexible;

  final AppBarSize _size;

  final TextStyle? titleTextStyle;
  final TextStyle? subtitleTextStyle;
  final TextAlign textAlign;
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
      mainAxisSize: .min,
      mainAxisAlignment: .center,
      crossAxisAlignment: .stretch,
      children: [
        DefaultTextStyle(
          style: titleTextStyle,
          textAlign: textAlign,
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
            textAlign: textAlign,
            softWrap: true,
            maxLines: _size == .small ? 1 : null,
            overflow: .ellipsis,
            child: subtitle,
          ),
      ],
    );
  }
}

/// Standard 48x48dp back navigation button for [SliverAppBar.leading].
class const AppBarBackButton({
  super.key,
  final VoidCallback? onPressed,
  final String tooltip = "Назад",
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    return SizedTouchTarget(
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
        tooltip: tooltip,
        onPressed: onPressed ?? () => Navigator.maybePop(context),
        icon: const ArrowBackIcon(),
      ),
    );
  }
}
