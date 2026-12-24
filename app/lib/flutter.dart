library;

// SDK packages

export 'package:flutter/foundation.dart' hide clampDouble;

export 'package:flutter/services.dart';

export 'package:flutter/physics.dart';

export 'package:flutter/rendering.dart'
    hide
        ChildLayoutHelper,
        FlexParentData,
        FloatingHeaderSnapConfiguration,
        OverScrollHeaderStretchConfiguration,
        PersistentHeaderShowOnScreenConfiguration,
        RenderFlex,
        RenderPadding,
        // ---
        // sliver_persistent_header
        RenderSliverPersistentHeader,
        RenderSliverScrollingPersistentHeader,
        RenderSliverPinnedPersistentHeader,
        RenderSliverFloatingPersistentHeader,
        RenderSliverFloatingPinnedPersistentHeader;

export 'package:material_ui/material_ui.dart'
    hide
        // package:layout
        // ---
        Padding,
        Align,
        Center,
        Flex,
        Row,
        Column,
        Flexible,
        Expanded,
        Spacer,
        // ---
        // package:material
        // ---
        DynamicSchemeVariant,
        // ---
        WidgetStateProperty,
        WidgetStatesConstraint,
        WidgetStateMap,
        WidgetStateMapper,
        WidgetStatePropertyAll,
        WidgetStatesController,
        // ---
        Material,
        MaterialType,
        // ---
        Icon,
        IconTheme,
        IconThemeData,
        // ---
        // Force migration to Material Symbols
        Icons,
        AnimatedIcons,
        PlatformAdaptiveIcons,
        // ---
        CircularProgressIndicator,
        LinearProgressIndicator,
        ProgressIndicator,
        // ---
        Checkbox,
        CheckboxTheme,
        CheckboxThemeData,
        // ---
        Switch,
        SwitchTheme,
        SwitchThemeData,
        // ---
        CornerRounding,
        RoundedPolygon,
        MaterialShapes,
        MaterialShapeBorder,
        // ---
        LoadingIndicator,
        LoadingIndicatorTheme,
        LoadingIndicatorThemeData,
        // ---
        // sliver_persistent_header
        SliverPersistentHeaderDelegate,
        SliverPersistentHeader;

// Third-party packages

export 'package:meta/meta.dart';
export 'package:layout/layout.dart';
export 'package:material/material.dart'
    hide
        GoogleSymbols,
        GoogleSymbolsOutlined,
        GoogleSymbolsRounded,
        GoogleSymbolsSharp,
        LuminousSymbols,
        Symbols;
export 'package:linked_layouts/linked_layouts.dart';
export 'package:touch_targets/touch_targets.dart';

// Icons
export 'src/icons/google_symbols/arrow_back.dart';
export 'src/icons/google_symbols/arrow_forward.dart';
export 'src/icons/google_symbols/check.dart';
export 'src/icons/google_symbols/chevron_forward.dart';
export 'src/icons/google_symbols/close.dart';
export 'src/icons/google_symbols/expand_less.dart';
export 'src/icons/google_symbols/expand_more.dart';
export 'src/icons/google_symbols/more_horiz.dart';
export 'src/icons/google_symbols/more_vert.dart';
export 'src/icons/google_symbols/search_spark.dart';
export 'src/icons/google_symbols/search.dart';

// Theme
export 'src/theme/dynamic_color.dart';
export 'src/theme/legacy.dart';
export 'src/theme/typography.dart';

// Widgets
export 'src/sliver_persistent_header/sliver_persistent_header.dart';
export 'src/app_bar_with_search.dart';
export 'src/expandable.dart';
export 'src/predictive_back_gesture_detector.dart';
export 'src/pull_to_refresh.dart';
export 'src/search_app_bar.dart';
export 'src/search_bar.dart';
export 'src/sliver_passthrough.dart';
