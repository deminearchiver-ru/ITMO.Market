import 'package:app/flutter.dart';
import 'package:app/models/models.dart';
import 'package:app/prototype/app_detail/backend_app_detail_screen.dart';
import 'package:app/prototype/app_detail/poc_app_detail_screen.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';

class AppDetailScreen extends StatelessWidget {
  const new({super.key, this.app, this.backendApp, this.backendAppId})
    : assert(
        app != null || backendApp != null || backendAppId != null,
        "Either app, backendApp, or backendAppId must be provided.",
      );

  final PrototypeAppItem? app;
  final AppInfo? backendApp;
  final String? backendAppId;

  @override
  Widget build(BuildContext context) =>
      switch (PrototypeConfigScope.of(context).dataSource) {
        .poc => PocAppDetailScreen(app: app ?? pocApps.first),
        .backend => BackendAppDetailScreen(
          appId: backendApp?.id ?? backendAppId!,
          initialApp: backendApp,
        ),
      };
}
