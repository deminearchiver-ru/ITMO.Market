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
            title: Text("Политика конфиденциальности"),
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
                        "Политика конфиденциальности ITMO.Market",
                        style: typescaleTheme.titleMediumEmphasized.toTextStyle(
                          color: colorTheme.onSurface,
                        ),
                      ),
                      Text(
                        "ITMO.Market подключается к настроенному серверу "
                        "каталога приложений Университета ИТМО для просмотра "
                        "приложений, скачивания APK-сборок и проверки версий "
                        "установленных пакетов на вашем устройстве.",
                        style: typescaleTheme.bodyMedium.toTextStyle(
                          color: colorTheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        "Проверка установленных пакетов и разрешения на "
                        "установку используются исключительно локально на "
                        "устройстве через системные API Android "
                        "(PackageManager и PackageInstaller). Персональные "
                        "данные не собираются и не передаются третьим лицам.",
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
