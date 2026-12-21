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
        RenderPadding;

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
        LoadingIndicatorThemeData;

// Third-party packages

export 'package:meta/meta.dart';
export 'package:layout/layout.dart';
export 'package:material/material.dart'
    hide
        CombiningBuilder,
        // ---
        GoogleSymbols,
        GoogleSymbolsOutlined,
        GoogleSymbolsRounded,
        GoogleSymbolsSharp,
        LuminousSymbols,
        MaterialSymbols,
        Symbols;
export 'package:linked_layouts/linked_layouts.dart';
export 'package:touch_targets/touch_targets.dart';

// Adjacent libraries

export 'icons/google_symbols/more_vert.dart';
export 'icons/google_symbols/search_spark.dart';
export 'theme/legacy.dart';
export 'theme/typography.dart';
export 'widgets/combining_builder.dart';
export 'widgets/dynamic_color.dart';
export 'widgets/pull_to_refresh.dart';
export 'widgets/search_app_bar.dart';
