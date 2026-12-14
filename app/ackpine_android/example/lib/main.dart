import 'dart:async';

import 'package:ackpine_android/ackpine_android.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AckpineExampleApp());
}

class AckpineExampleApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: "Ackpine Android Example",
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const AckpineExampleHome(),
  );
}

class AckpineExampleHome extends StatefulWidget {
  const new({super.key});

  @override
  State<AckpineExampleHome> createState() => _AckpineExampleHomeState();
}

class _AckpineExampleHomeState extends State<AckpineExampleHome> {
  final _apkUriController = TextEditingController(
    text: "file:///sdcard/Download/sample.apk",
  );
  final _packageNameController = TextEditingController(
    text: "com.example.sample",
  );

  String _status = "Ready";
  InstallerCapabilities? _installerCapabilities;
  UninstallerCapabilities? _uninstallerCapabilities;
  InstallSession? _activeInstall;
  UninstallSession? _activeUninstall;
  StreamSubscription<SessionState<InstallFailure>>? _installStateSub;
  StreamSubscription<SessionProgress>? _installProgressSub;
  double? _installProgress;

  @override
  void initState() {
    super.initState();
    _loadCapabilities();
  }

  @override
  void dispose() {
    unawaited(_installStateSub?.cancel());
    unawaited(_installProgressSub?.cancel());
    _apkUriController.dispose();
    _packageNameController.dispose();
    super.dispose();
  }

  void _loadCapabilities() {
    try {
      Ackpine.enableLogcatLogger();
      final installer = Ackpine.packageInstaller.getCapabilities();
      final uninstaller = Ackpine.packageUninstaller.getCapabilities();
      setState(() {
        _installerCapabilities = installer;
        _uninstallerCapabilities = uninstaller;
      });
    } on Object catch (e) {
      setState(() => _status = "Capabilities unavailable: $e");
    }
  }

  Future<void> _startInstall() async {
    final uri = Uri.tryParse(_apkUriController.text.trim());
    if (uri == null || !uri.hasScheme) {
      setState(() => _status = "Enter a valid file:// or content:// APK URI.");
      return;
    }

    await _installStateSub?.cancel();
    await _installProgressSub?.cancel();

    try {
      final session = Ackpine.packageInstaller.createSession(
        InstallParameters(
          apk: uri,
          confirmation: .immediate,
          packageSource: .store,
        ),
      );
      setState(() {
        _activeInstall = session;
        _installProgress = 0.0;
        _status = "Created install session ${session.id}";
      });

      _installProgressSub = session.progress.listen((progress) {
        if (!mounted) return;
        setState(() => _installProgress = progress.fraction);
      });
      _installStateSub = session.states.listen((state) {
        if (!mounted) return;
        setState(() => _status = "Install state: $state");
      });

      final result = await session.awaitResult();
      if (!mounted) return;
      final summary = switch (result) {
        SessionSucceeded() => "Install succeeded!",
        SessionFailed(:final failure) => "Install failed: $failure",
      };
      setState(() => _status = summary);
    } on SessionCancelledException {
      if (!mounted) return;
      setState(() => _status = "Install cancelled.");
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _status = "Install error: $e");
    }
  }

  Future<void> _startUninstall() async {
    final packageName = _packageNameController.text.trim();
    if (packageName.isEmpty) {
      setState(() => _status = "Enter a package name to uninstall.");
      return;
    }

    try {
      final session = Ackpine.packageUninstaller.createSession(
        UninstallParameters(packageName: packageName, confirmation: .immediate),
      );
      setState(() {
        _activeUninstall = session;
        _status = "Created uninstall session ${session.id}";
      });

      final result = await session.awaitResult();
      if (!mounted) return;
      final summary = switch (result) {
        SessionSucceeded() => "Uninstall succeeded!",
        SessionFailed(:final failure) => "Uninstall failed: $failure",
      };
      setState(() => _status = summary);
    } on SessionCancelledException {
      if (!mounted) return;
      setState(() => _status = "Uninstall cancelled.");
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _status = "Uninstall error: $e");
    }
  }

  Future<void> _listActiveSessions() async {
    try {
      final installs = await Ackpine.packageInstaller.getActiveSessions();
      final uninstalls = await Ackpine.packageUninstaller.getActiveSessions();
      if (!mounted) return;
      setState(
        () => _status =
            "Active sessions — installs: ${installs.length}, "
            "uninstalls: ${uninstalls.length}",
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _status = "Session query error: $e");
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Ackpine Android Example")),
    body: ListView(
      padding: const .all(16),
      children: [
        Text(_status, style: Theme.of(context).textTheme.bodyLarge),
        if (_installProgress != null) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(value: _installProgress),
        ],
        const SizedBox(height: 16),
        if (_installerCapabilities != null)
          Text("Installer capabilities: $_installerCapabilities"),
        if (_uninstallerCapabilities != null)
          Text("Uninstaller capabilities: $_uninstallerCapabilities"),
        const SizedBox(height: 24),
        TextField(
          controller: _apkUriController,
          decoration: const InputDecoration(
            labelText: "APK URI (file:// or content://)",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _startInstall,
              child: const Text("Install APK"),
            ),
            OutlinedButton(
              onPressed: _activeInstall?.cancel,
              child: const Text("Cancel Install"),
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _packageNameController,
          decoration: const InputDecoration(
            labelText: "Package name to uninstall",
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _startUninstall,
              child: const Text("Uninstall Package"),
            ),
            OutlinedButton(
              onPressed: _activeUninstall?.cancel,
              child: const Text("Cancel Uninstall"),
            ),
          ],
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: _listActiveSessions,
          child: const Text("List Active Sessions"),
        ),
      ],
    ),
  );
}
