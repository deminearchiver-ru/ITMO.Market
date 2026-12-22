import 'package:app/flutter.dart';
import 'package:app/prototype/view_models/view_models.dart';
import 'package:skeletonizer/skeletonizer.dart';

class const AppIconTile({super.key, 
  required final AppIconSpec spec,
  required final double size,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final corner = size >= 72.0
        ? shapeTheme.cornerLarge
        : shapeTheme.cornerMedium;
    final fallbackIcon = Align.center(
      child: Icon(
        MaterialSymbols.android_rounded,
        size: size * 0.52,
        opticalSize: (size * 0.52).clamp(20.0, 48.0),
        color: colorTheme.onSurfaceVariant,
      ),
    );

    return Skeleton.unite(
      child: SizedBox.square(
        dimension: size,
        child: switch (spec) {
          PocAppIconSpec(:final hasIcon, :final color, :final icon) => Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: corner),
            color: hasIcon ? color : colorTheme.surfaceContainerHigh,
            child: hasIcon
                ? Align.center(
                    child: Icon(
                      icon,
                      size: size * 0.52,
                      opticalSize: (size * 0.52).clamp(20.0, 48.0),
                      color: Colors.white,
                    ),
                  )
                : fallbackIcon,
          ),
          NetworkAppIconSpec(:final uri, :final hasIcon) => Surface(
            clipBehavior: .antiAlias,
            shape: shapeTheme.applyCorner(corner: corner),
            color: colorTheme.surfaceContainerHigh,
            child: hasIcon
                ? Image.network(
                    uri.toString(),
                    width: size,
                    height: size,
                    fit: .cover,
                    loadingBuilder: (_, child, progress) =>
                        progress == null ? child : fallbackIcon,
                    errorBuilder: (_, _, _) => fallbackIcon,
                  )
                : fallbackIcon,
          ),
        },
      ),
    );
  }
}
