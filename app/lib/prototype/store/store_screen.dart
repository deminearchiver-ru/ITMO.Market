import 'package:app/flutter.dart';
import 'package:app/models/models.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/store/backend_store_screen.dart';
import 'package:app/prototype/store/poc_store_screen.dart';

class StoreScreen extends StatelessWidget {
  const new({super.key, this.category, this.backendCategory});

  final PrototypeCategory? category;
  final AppCategory? backendCategory;

  @override
  Widget build(BuildContext context) =>
      switch (PrototypeConfigScope.of(context).dataSource) {
        .poc => PocStoreScreen(category: category),
        .backend => BackendStoreScreen(category: backendCategory),
      };
}
