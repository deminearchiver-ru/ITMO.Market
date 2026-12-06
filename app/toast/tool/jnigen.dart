import 'dart:io';

import 'package:jnigen/jnigen.dart';

const _pluginClass = "ru.deminearchiver.itmo_market.toast.ToastPlugin";

Future<void> main(List<String> args) async {
  final packageRoot = Platform.script.resolve("../");
  Directory.current = packageRoot.toFilePath();

  await JniGenerator(
    input: Input(
      classes: [_pluginClass],
      backend: SummarizerBackend.asm,
      androidSdk: AndroidSdk(
        addGradleDeps: true,
        androidExample: packageRoot.resolve("example/"),
      ),
    ),
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve("lib/src/toast_bindings.g.dart"),
        structure: OutputStructure.singleFile,
      ),
      preamble: "// coverage:ignore-file\n// ignore_for_file: type=lint",
      generateStubs: false,
    ),
    visitors: [
      Visitor(
        classDecl: (node) {
          if (node.binaryName != _pluginClass) {
            node.isIncluded = false;
          }
        },
        method: (node) {
          if (!const {"show", "cancel"}.contains(node.originalName)) {
            node.isIncluded = false;
          }
        },
        field: (node) {
          node.isIncluded = false;
        },
      ),
    ],
  ).generate();
}
