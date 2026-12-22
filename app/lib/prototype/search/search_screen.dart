import 'package:app/flutter.dart';
import 'package:app/models/models.dart';
import 'package:app/prototype/config/config.dart';
import 'package:app/prototype/poc/poc.dart';
import 'package:app/prototype/search/backend_search_screen.dart';
import 'package:app/prototype/search/poc_search_screen.dart';

class AppSearchScreen extends StatelessWidget {
  const new({super.key, this.category, this.backendCategory});

  final PrototypeCategory? category;
  final AppCategory? backendCategory;

  @override
  Widget build(BuildContext context) =>
      switch (PrototypeConfigScope.of(context).dataSource) {
        .poc => PocAppSearchScreen(category: category),
        .backend => BackendAppSearchScreen(category: backendCategory),
      };
}
