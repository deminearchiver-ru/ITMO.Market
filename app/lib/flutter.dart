library;

// SDK packages

export 'package:flutter/foundation.dart';

export 'package:flutter/services.dart';

export 'package:flutter/physics.dart';

export 'package:flutter/rendering.dart';

export 'package:material_ui/material_ui.dart'
    hide
        // ---
        CornerRounding,
        RoundedPolygon,
        MaterialShapes,
        MaterialShapeBorder,
        // ---
        ColorScheme,
        TextTheme,
        Typography;

// Third-party packages

export 'package:meta/meta.dart';
export 'package:linked_layouts/linked_layouts.dart';
export 'package:touch_targets/touch_targets.dart';
export 'package:material_3p/material_color_utilities.dart';
export 'package:material_3p/material_shapes.dart';

// Adjacent libraries

export 'src/theme/color_scheme.dart';
export 'src/theme/text_theme.dart';
export 'src/theme/typography.dart';
