import 'package:app/flutter.dart';

class const PrivacyPolicyPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.mediumFlexible(
            leading: AppBarBackButton(),
            title: Text("Privacy policy"),
          ),
          SliverPadding(
            padding: .fromLTRB(
              padding.left + 8.0,
              4.0,
              padding.right + 8.0,
              padding.bottom + 16.0,
            ),
            sliver: SliverToBoxAdapter(
              child: Surface(
                clipBehavior: .antiAlias,
                color: colorTheme.surface,
                shape: shapeTheme.applyCorner(
                  corner: shapeTheme.cornerExtraLarge,
                ),
                child: Padding(
                  padding: const .all(20.0),
                  child: Flex.vertical(
                    mainAxisSize: .min,
                    crossAxisAlignment: .stretch,
                    spacing: 12.0,
                    children: [
                      Text(
                        "ITMO.Market Privacy Notice",
                        style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                          color: colorTheme.onSurface,
                        ),
                      ),
                      Text(
                        "ITMO.Market connects to the configured university app "
                        "catalog backend to browse applications, download APK "
                        "builds, and check installed package versions on your "
                        "device.",
                        style: typescaleTheme.bodyMedium.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        "Installed package queries and installation permissions "
                        "are used strictly on-device via Android's "
                        "PackageManager and PackageInstaller APIs. No personal "
                        "data is collected or shared with third parties.",
                        style: typescaleTheme.bodyMedium.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
