import 'package:app/app.dart' show AppTheme;
import 'package:app/flutter.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/onboarding/onboarding.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/store/store.dart';
import 'package:flutter/gestures.dart';

class PrototypeApp extends StatefulWidget {
  const new({super.key});

  @override
  State<PrototypeApp> createState() => _PrototypeAppState();
}

class _PrototypeAppState extends State<PrototypeApp> {
  final _config = PrototypeConfigController();
  final _installStore = InstallStore();

  @override
  void dispose() {
    _config.dispose();
    _installStore.dispose();
    super.dispose();
  }

  Widget _buildNavigatorWrapper(BuildContext context, Widget? child) {
    if (child == null) return const SizedBox.shrink();
    final colorTheme = ColorTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    return DefaultLocalizedTextStyle(
      style: typescaleTheme.bodyLarge.toTextStyle(color: colorTheme.onSurface),
      child: TouchGroup(child: child),
    );
  }

  Widget _buildApp(BuildContext context) => ListenableBuilder(
    listenable: _config,
    builder: (context, _) {
      final Widget app = RawMaterialApp(
        key: ValueKey((_config.dataSource, _config.backendBaseUri)),

        // Debugging
        debugShowCheckedModeBanner: false,
        scrollBehavior: kDebugMode
            ? const MaterialScrollBehavior().copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
              )
            : null,

        // Localization
        title: "ITMO.Market",

        // Navigation
        builder: _buildNavigatorWrapper,
        home: _config.enteredStore
            ? const StoreScreen()
            : const OnboardingScreen(),
      );

      final Widget scopedApp = switch (_config.dataSource) {
        .poc => InstallStoreScope(notifier: _installStore, child: app),
        .backend => BackendDependencyScope(
          key: ValueKey(_config.backendBaseUri),
          baseUri: _config.backendBaseUri,
          child: app,
        ),
      };

      return PrototypeConfigScope(notifier: _config, child: scopedApp);
    },
  );

  @override
  Widget build(BuildContext context) {
    final appBuilder = Builder(key: GlobalObjectKey(this), builder: _buildApp);
    return AppTheme(child: appBuilder);
  }
}
