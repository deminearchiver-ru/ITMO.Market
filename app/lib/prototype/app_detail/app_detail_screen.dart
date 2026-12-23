import 'package:app/flutter.dart';
import 'package:app/prototype/models/models.dart';
import 'package:app/prototype/app_detail/backend_app_detail_screen.dart';
import 'package:app/prototype/app_detail/poc_app_detail_screen.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';

class const AppDetailScreen({
  super.key,
  final PrototypeAppItem? app,
  final AppInfo? backendApp,
  final String? backendAppId,
}) extends StatelessWidget {
  this : assert(
           app != null || backendApp != null || backendAppId != null,
           "Either app, backendApp, or backendAppId must be provided.",
         );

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
