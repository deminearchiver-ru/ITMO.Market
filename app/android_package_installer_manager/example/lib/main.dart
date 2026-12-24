import 'dart:typed_data';

import 'package:android_package_installer_manager/android_package_installer_manager.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PackageInstallerManagerExampleApp());
}

class PackageInstallerManagerExampleApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Android Package Installer & Manager Example",
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const ExampleHomePage(),
  );
}

class ExampleHomePage extends StatefulWidget {
  const new({super.key});

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  static const _pm = AndroidPackageManager.instance;
  static const _installer = AndroidPackageInstaller.instance;

  final _packageNameController = TextEditingController(
    text: "com.android.settings",
  );
  final _apkPathsController = TextEditingController(
    text: "/sdcard/Download/sample.apk",
  );

  String _status = "Ready";
  bool? _canInstallPackages;
  int? _installedCount;
  Uint8List? _inspectedIcon;
  bool _isInstalling = false;

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  @override
  void dispose() {
    _packageNameController.dispose();
    _apkPathsController.dispose();
    super.dispose();
  }

  void _loadOverview() {
    try {
      final canInstall = _pm.canRequestPackageInstalls();
      final packages = _pm.getInstalledPackages();
      setState(() {
        _canInstallPackages = canInstall;
        _installedCount = packages.length;
        _status =
            "Can install: $canInstall · Visible packages: ${packages.length}";
      });
    } on Object catch (e) {
      setState(() => _status = "PackageManager unavailable: $e");
    }
  }

  void _inspectPackage() {
    final packageName = _packageNameController.text.trim();
    if (packageName.isEmpty) {
      setState(() => _status = "Enter a package name to inspect.");
      return;
    }

    try {
      final info = _pm.getPackageInfo(
        packageName: packageName,
        flags: PackageInfoFlags(const {.getSigningCertificates}),
      );
      if (info == null) {
        setState(() {
          _inspectedIcon = null;
          _status = "Package not found: $packageName";
        });
        return;
      }

      final label = _pm.getApplicationLabel(packageName: packageName);
      final source = _pm.getInstallSourceInfo(packageName: packageName);
      final icon = _pm.getApplicationIcon(packageName: packageName);
      setState(() {
        _inspectedIcon = icon;
        _status =
            "${label ?? packageName} "
            "v${info.versionName ?? "?"} (${info.effectiveVersionCode ?? "?"})\n"
            "Installer: ${source?.installingPackageName ?? "unknown"} · "
            "Update owner: ${source?.updateOwnerPackageName ?? "none"}";
      });
    } on Object catch (e) {
      setState(() => _status = "Inspect error: $e");
    }
  }

  void _openPackage() {
    final packageName = _packageNameController.text.trim();
    if (packageName.isEmpty) return;
    try {
      final launched = _pm.openApp(packageName);
      setState(
        () => _status = launched
            ? "Launched $packageName"
            : "No launcher activity found for $packageName",
      );
    } on Object catch (e) {
      setState(() => _status = "Open error: $e");
    }
  }

  Future<void> _installApks() async {
    final paths = _apkPathsController.text
        .split(",")
        .map((path) => path.trim())
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    if (paths.isEmpty) {
      setState(() => _status = "Enter one or more comma-separated APK paths.");
      return;
    }

    setState(() {
      _isInstalling = true;
      _status = "Installing ${paths.length} APK(s)...";
    });
    try {
      final result = await _installer.installApks(apkFilePaths: paths);
      if (!mounted) return;
      setState(
        () => _status = "Install result: ${result.name} (${result.code})",
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _status = "Install error: $e");
    } finally {
      if (mounted) {
        setState(() => _isInstalling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Package Installer & Manager")),
    body: ListView(
      padding: const .all(16),
      children: [
        if (_inspectedIcon != null) ...[
          Align(
            alignment: .centerLeft,
            child: Image.memory(_inspectedIcon!, width: 48, height: 48),
          ),
          const SizedBox(height: 12),
        ],
        Text(_status, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        if (_canInstallPackages != null || _installedCount != null)
          Text(
            "canRequestPackageInstalls=$_canInstallPackages · "
            "installedPackages=$_installedCount",
          ),
        const SizedBox(height: 20),
        TextField(
          controller: _packageNameController,
          decoration: const InputDecoration(
            labelText: "Package name",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _inspectPackage,
              child: const Text("Inspect Package"),
            ),
            OutlinedButton(
              onPressed: _openPackage,
              child: const Text("Open App"),
            ),
            OutlinedButton(
              onPressed: _loadOverview,
              child: const Text("Refresh Overview"),
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _apkPathsController,
          decoration: const InputDecoration(
            labelText: "APK path(s) (comma-separated for splits)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _isInstalling ? null : _installApks,
          child: Text(_isInstalling ? "Installing..." : "Install APK(s)"),
        ),
      ],
    ),
  );
}
