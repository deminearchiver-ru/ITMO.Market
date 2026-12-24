import 'package:app/app.dart';
import 'package:app/bootstrap.dart';
import 'package:app/flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrap = VendingBootstrap();
  await bootstrap.initialize();
  runApp(VendingApp(bootstrap: bootstrap));
}
