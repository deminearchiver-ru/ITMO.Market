import 'dart:async';
import 'dart:isolate';

import 'package:material_ui/material_ui.dart';
import 'package:toast/toast.dart';

void main() {
  runApp(const ToastExampleApp());
}

class ToastExampleApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: "Toast Plugin Example",
    home: ToastExamplePage(),
  );
}

class ToastExamplePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ToastExamplePage> createState() => _ToastExamplePageState();
}

class _ToastExamplePageState extends State<ToastExamplePage> {
  var _counter = 0;

  Future<void> _showFromBackgroundIsolate() async {
    final count = ++_counter;
    await Isolate.run(() {
      ToastAndroid.registerWith();
      Toast.show("Background isolate toast #$count");
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Toast Plugin Example")),
    body: Center(
      child: Column(
        mainAxisSize: .min,
        spacing: 12.0,
        children: [
          FilledButton(
            onPressed: () => Toast.show("Short toast #${++_counter}"),
            child: const Text("Show Short"),
          ),
          FilledButton(
            onPressed: () =>
                Toast.show("Long toast #${++_counter}", duration: .long),
            child: const Text("Show Long"),
          ),
          FilledButton.tonal(
            onPressed: () {
              Toast.cancel();
              Toast.show("Replaced toast #${++_counter}");
            },
            child: const Text("Cancel & Show"),
          ),
          FilledButton.tonal(
            onPressed: () => unawaited(_showFromBackgroundIsolate()),
            child: const Text("Show from Background Isolate"),
          ),
          const OutlinedButton(
            onPressed: Toast.cancel,
            child: Text("Cancel Active Toasts"),
          ),
        ],
      ),
    ),
  );
}
