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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final packageManager = context.read<PackageManagerRepository>();
    final isAndroidSupported = packageManager.isSupported;
    final canInstall = packageManager.canRequestPackageInstalls();
    final apiBaseUri = widget.apiBaseUri;

    final items = <Widget>[
      if (isAndroidSupported)
        ListItemContainer(
          isFirst: true,
          isLast:
              apiBaseUri == null &&
              widget.onReplayOnboarding == null &&
              widget.onPrivacyPolicyPressed == null,
          child: ListItemInteraction(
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
        ),
      if (apiBaseUri != null)
        ListItemContainer(
          isFirst: !isAndroidSupported,
          isLast:
              widget.onReplayOnboarding == null &&
              widget.onPrivacyPolicyPressed == null,
          child: ListItemLayout(
            leading: const Icon(MaterialSymbols.dns_rounded),
            label: const Text("Backend server"),
            supporting: Text(apiBaseUri.toString()),
          ),
        ),
      if (widget.onReplayOnboarding case final onReplayOnboarding?)
        ListItemContainer(
          isFirst: !isAndroidSupported && apiBaseUri == null,
          isLast: widget.onPrivacyPolicyPressed == null,
          child: ListItemInteraction(
            onTap: onReplayOnboarding,
            child: const ListItemLayout(
              leading: Icon(MaterialSymbols.replay_rounded),
              label: Text("Replay onboarding"),
              supporting: Text("Review welcome & installation permissions"),
              trailing: ChevronForwardIcon(),
            ),
          ),
        ),
      if (widget.onPrivacyPolicyPressed case final onPrivacyPolicyPressed?)
        ListItemContainer(
          isFirst:
              !isAndroidSupported &&
              apiBaseUri == null &&
              widget.onReplayOnboarding == null,
          isLast: true,
          child: ListItemInteraction(
            onTap: onPrivacyPolicyPressed,
            child: const ListItemLayout(
              leading: Icon(MaterialSymbols.policy_rounded),
              label: Text("Privacy policy"),
              supporting: Text("Data handling & permissions overview"),
              trailing: ChevronForwardIcon(),
            ),
          ),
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
