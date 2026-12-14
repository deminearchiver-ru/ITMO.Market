import 'dart:io';

import 'package:jnigen/jnigen.dart';

const _packagePrefix = "ru.deminearchiver.itmo_market.ackpine_android";

const _pluginClass = "$_packagePrefix.AckpinePlugin";
const _sessionIdsCallbackClass = "$_packagePrefix.AckpineSessionIdsCallback";
const _stateCallbackClass = "$_packagePrefix.AckpineStateCallback";
const _progressCallbackClass = "$_packagePrefix.AckpineProgressCallback";
const _loggerCallbackClass = "$_packagePrefix.AckpineLoggerCallback";

const _allowedClasses = <String>{
  _pluginClass,
  _sessionIdsCallbackClass,
  _stateCallbackClass,
  _progressCallbackClass,
  _loggerCallbackClass,
};

const _allowedMethods = <String>{
  // AckpinePlugin
  "deleteNotificationChannel",
  "enableLogcatLogger",
  "setLogger",
  "getInstallerCapabilities",
  "getUninstallerCapabilities",
  "createInstallSession",
  "getInstallSessionAsync",
  "getInstallSessionsAsync",
  "getInstallSessionFlags",
  "launchInstallSession",
  "commitInstallSession",
  "cancelInstallSession",
  "addInstallStateListener",
  "addInstallProgressListener",
  "createUninstallSession",
  "getUninstallSessionAsync",
  "getUninstallSessionsAsync",
  "getUninstallSessionFlags",
  "launchUninstallSession",
  "commitUninstallSession",
  "cancelUninstallSession",
  "addUninstallStateListener",
  "disposeSubscription",
  // AckpineSessionIdsCallback
  "onSuccess",
  "onError",
  // AckpineStateCallback
  "onStateChanged",
  // AckpineProgressCallback
  "onProgressChanged",
  "onComplete",
  // AckpineLoggerCallback
  "onLog",
};

Future<void> main(List<String> args) async {
  final packageRoot = Platform.script.resolve("../");
  Directory.current = packageRoot.toFilePath();

  await JniGenerator(
    input: Input(
      classes: _allowedClasses.toList(growable: false),
      backend: SummarizerBackend.asm,
      androidSdk: AndroidSdk(
        addGradleDeps: true,
        androidExample: packageRoot.resolve("example/"),
      ),
    ),
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve("lib/src/ackpine_bindings.g.dart"),
        structure: OutputStructure.singleFile,
      ),
      preamble: "// coverage:ignore-file\n// ignore_for_file: type=lint",
      generateStubs: false,
    ),
    visitors: [
      Visitor(
        classDecl: (node) {
          if (!_allowedClasses.contains(node.binaryName)) {
            node.isIncluded = false;
          }
        },
        method: (node) {
          if (!_allowedMethods.contains(node.originalName)) {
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
