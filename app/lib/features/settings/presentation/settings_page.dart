import 'dart:async';

import 'package:app/data/data.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class const SettingsPage({
  super.key,
  final Uri? apiBaseUri,
  final VoidCallback? onReplayOnboarding,
  final VoidCallback? onPrivacyPolicyPressed,
}) extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  bool _canPostNotifications = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshNotificationPermission());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed && mounted) {
      setState(() {});
      unawaited(_refreshNotificationPermission());
    }
  }

  Future<void> _refreshNotificationPermission() async {
    final installRepository = context.read<PackageInstallRepository>();
    final granted = await installRepository.hasNotificationPermission();
    if (!mounted || granted == _canPostNotifications) return;
    setState(() => _canPostNotifications = granted);
  }

  Future<void> _requestNotificationPermission() async {
    final installRepository = context.read<PackageInstallRepository>();
    final granted = await installRepository.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _canPostNotifications = granted);
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final packageManager = context.read<PackageManagerRepository>();
    final isAndroidSupported = packageManager.isSupported;
    final canInstall = packageManager.canRequestPackageInstalls();
    final apiBaseUri = widget.apiBaseUri;

    final entries = <Widget>[
      if (isAndroidSupported)
        ListItemInteraction(
          onTap: packageManager.openInstallUnknownAppsSettings,
          child: ListItemLayout(
            leading: Icon(
              canInstall
                  ? MaterialSymbols.verified_user_rounded
                  : MaterialSymbols.install_mobile_rounded,
              color: canInstall ? colorTheme.primary : colorTheme.error,
            ),
            label: const Text("Install unknown apps"),
            supporting: Text(
              canInstall
                  ? "Allowed · ITMO.Market can install APK updates"
                  : "Permission required to install applications",
            ),
            trailing: const ChevronForwardIcon(),
          ),
        ),
      if (isAndroidSupported)
        ListItemInteraction(
          onTap: _canPostNotifications
              ? null
              : () => unawaited(_requestNotificationPermission()),
          child: ListItemLayout(
            leading: Icon(
              _canPostNotifications
                  ? MaterialSymbols.notifications_active_rounded
                  : MaterialSymbols.notifications_off_rounded,
              color: _canPostNotifications
                  ? colorTheme.primary
                  : colorTheme.tertiary,
            ),
            label: const Text("Download notifications"),
            supporting: Text(
              _canPostNotifications
                  ? "Allowed · Shows background download progress"
                  : "Tap to allow background download progress alerts",
            ),
            trailing: _canPostNotifications
                ? null
                : const ChevronForwardIcon(),
          ),
        ),
      if (apiBaseUri != null)
        ListItemLayout(
          leading: const Icon(MaterialSymbols.dns_rounded),
          label: const Text("Backend server"),
          supporting: Text(apiBaseUri.toString()),
        ),
      if (widget.onReplayOnboarding case final onReplayOnboarding?)
        ListItemInteraction(
          onTap: onReplayOnboarding,
          child: const ListItemLayout(
            leading: Icon(MaterialSymbols.replay_rounded),
            label: Text("Replay onboarding"),
            supporting: Text("Review welcome & installation permissions"),
            trailing: ChevronForwardIcon(),
          ),
        ),
      if (widget.onPrivacyPolicyPressed case final onPrivacyPolicyPressed?)
        ListItemInteraction(
          onTap: onPrivacyPolicyPressed,
          child: const ListItemLayout(
            leading: Icon(MaterialSymbols.policy_rounded),
            label: Text("Privacy policy"),
            supporting: Text("Data handling & permissions overview"),
            trailing: ChevronForwardIcon(),
          ),
        ),
    ];

    final items = [
      for (var i = 0; i < entries.length; i++)
        ListItemContainer(
          isFirst: i == 0,
          isLast: i == entries.length - 1,
          child: entries[i],
        ),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.largeFlexible(
            containerColor: colorTheme.surfaceContainer,
            scrolledUnderContainerColor: colorTheme.surfaceContainerHighest,
            leading: const AppBarBackButton(),
            title: const Text("Settings"),
            subtitle: const Text("ITMO.Market preferences & permissions"),
          ),
          SliverPadding(
            padding: .fromLTRB(
              padding.left + 8.0,
              4.0,
              padding.right + 8.0,
              padding.bottom + 16.0,
            ),
            sliver: SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 2.0),
              itemBuilder: (_, index) => items[index],
            ),
          ),
        ],
      ),
    );
  }
}
