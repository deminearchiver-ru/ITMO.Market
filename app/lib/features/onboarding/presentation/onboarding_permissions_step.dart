import 'package:app/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:app/flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Step 2 of onboarding: prompts the user to grant Android's "Install unknown
/// apps" permission so ITMO.Market can install APK builds directly.
class const OnboardingPermissionsStep({
  super.key,
  required final VoidCallback onBack,
  required final VoidCallback onNext,
  final VoidCallback? onPrivacyPolicyPressed,
}) extends StatefulWidget {
  @override
  State<OnboardingPermissionsStep> createState() =>
      _OnboardingPermissionsStepState();
}

class _OnboardingPermissionsStepState extends State<OnboardingPermissionsStep>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<OnboardingBloc>().add(
      const OnboardingPermissionStatusRefreshed(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == .resumed && mounted) {
      context.read<OnboardingBloc>().add(
        const OnboardingPermissionStatusRefreshed(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);
    final padding = MediaQuery.paddingOf(context);
    final state = context.watch<OnboardingBloc>().state;

    final isAndroid = state.isAndroidPermissionsSupported;
    final isGranted = state.hasInstallPermission;

    final (
      statusBgColor,
      statusFgColor,
      statusIcon,
      statusLabel,
    ) = switch ((isAndroid, isGranted)) {
      (false, _) => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        MaterialSymbols.check_circle_rounded,
        "Not required on this device",
      ),
      (true, true) => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        MaterialSymbols.check_circle_rounded,
        "Permission granted",
      ),
      (true, false) => (
        colorTheme.tertiaryContainer,
        colorTheme.onTertiaryContainer,
        MaterialSymbols.pending_rounded,
        "Permission needed",
      ),
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.mediumFlexible(
            leading: AppBarBackButton(onPressed: widget.onBack),
            title: const Text("Permissions"),
            subtitle: const Text("Required to install apps directly"),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: .fromLTRB(
                padding.left + 16.0,
                8.0,
                padding.right + 16.0,
                padding.bottom + 24.0,
              ),
              child: Flex.vertical(
                crossAxisAlignment: .stretch,
                children: [
                  Surface(
                    clipBehavior: .antiAlias,
                    color: colorTheme.surface,
                    shape: shapeTheme.applyCorner(
                      corner: shapeTheme.cornerExtraLarge,
                    ),
                    child: Padding(
                      padding: const .all(20.0),
                      child: Flex.vertical(
                        mainAxisSize: .min,
                        crossAxisAlignment: .stretch,
                        spacing: 16.0,
                        children: [
                          Flex.horizontal(
                            spacing: 14.0,
                            crossAxisAlignment: .center,
                            children: [
                              SizedBox.square(
                                dimension: 48.0,
                                child: Surface(
                                  clipBehavior: .antiAlias,
                                  shape: RoundedPolygonBorder(
                                    polygon: MaterialShapes.cookie6Sided,
                                  ),
                                  color: colorTheme.primaryContainer,
                                  child: Align.center(
                                    child: Icon(
                                      isGranted
                                          ? MaterialSymbols
                                                .verified_user_rounded
                                          : MaterialSymbols
                                                .install_mobile_rounded,
                                      size: 24.0,
                                      opticalSize: 24.0,
                                      color: colorTheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                              Flexible.tight(
                                child: Flex.vertical(
                                  mainAxisSize: .min,
                                  crossAxisAlignment: .start,
                                  spacing: 4.0,
                                  children: [
                                    Text(
                                      "Install unknown apps",
                                      style: typescaleTheme
                                          .titleMediumEmphasized
                                          .toTextStyle(
                                            color: colorTheme.onSurface,
                                          ),
                                    ),
                                    Surface(
                                      clipBehavior: .antiAlias,
                                      shape: shapeTheme.applyCorner(
                                        corner: shapeTheme.cornerFull,
                                      ),
                                      color: statusBgColor,
                                      child: Padding(
                                        padding: const .symmetric(
                                          horizontal: 10.0,
                                          vertical: 4.0,
                                        ),
                                        child: Flex.horizontal(
                                          mainAxisSize: .min,
                                          spacing: 6.0,
                                          children: [
                                            Icon(
                                              statusIcon,
                                              fill: 1.0,
                                              size: 14.0,
                                              opticalSize: 16.0,
                                              color: statusFgColor,
                                            ),
                                            Text(
                                              statusLabel,
                                              style: typescaleTheme.labelSmall
                                                  .toTextStyle(
                                                    color: statusFgColor,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "ITMO.Market downloads signed APK builds directly "
                            "from ITMO servers and hands them to Android's "
                            "system PackageInstaller. Enabling this permission "
                            "lets you install and update university apps "
                            "without interruption.",
                            style: typescaleTheme.bodyMedium.toTextStyle(
                              color: colorTheme.onSurfaceVariant,
                            ),
                          ),
                          if (isAndroid && !isGranted)
                            SizedTouchTarget(
                              minimumSize: const .square(48.0),
                              child: FilledButton(
                                style: LegacyThemeFactory.createButtonStyle(
                                  colorTheme: colorTheme,
                                  elevationTheme: elevationTheme,
                                  shapeTheme: shapeTheme,
                                  stateTheme: stateTheme,
                                  typescaleTheme: typescaleTheme,
                                  size: .small,
                                  color: .tonal,
                                  tapTargetSize: .shrinkWrap,
                                ),
                                onPressed: () => context
                                    .read<OnboardingBloc>()
                                    .add(
                                      const OnboardingInstallPermissionRequested(),
                                    ),
                                child: const Flex.horizontal(
                                  mainAxisSize: .min,
                                  spacing: 8.0,
                                  children: [
                                    Icon(
                                      MaterialSymbols.settings_rounded,
                                      size: 18.0,
                                      opticalSize: 20.0,
                                    ),
                                    Text("Open Android Settings"),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.onPrivacyPolicyPressed
                      case final onPrivacyPolicyPressed?) ...[
                    const SizedBox(height: 12.0),
                    Align.center(
                      child: SizedTouchTarget(
                        minimumSize: const .square(48.0),
                        child: TextButton(
                          style: LegacyThemeFactory.createButtonStyle(
                            colorTheme: colorTheme,
                            elevationTheme: elevationTheme,
                            shapeTheme: shapeTheme,
                            stateTheme: stateTheme,
                            typescaleTheme: typescaleTheme,
                            size: .extraSmall,
                            color: .text,
                            tapTargetSize: .shrinkWrap,
                          ),
                          onPressed: onPrivacyPolicyPressed,
                          child: const Text("Privacy policy"),
                        ),
                      ),
                    ),
                  ],
                  const Flexible.tight(child: SizedBox(height: 24.0)),
                  Flex.vertical(
                    mainAxisSize: .min,
                    crossAxisAlignment: .stretch,
                    spacing: 8.0,
                    children: [
                      SizedTouchTarget(
                        minimumSize: const .square(48.0),
                        child: FilledButton(
                          style: LegacyThemeFactory.createButtonStyle(
                            colorTheme: colorTheme,
                            elevationTheme: elevationTheme,
                            shapeTheme: shapeTheme,
                            stateTheme: stateTheme,
                            typescaleTheme: typescaleTheme,
                            size: .medium,
                            color: .filled,
                            tapTargetSize: .shrinkWrap,
                          ),
                          onPressed: isAndroid && !isGranted
                              ? () => context.read<OnboardingBloc>().add(
                                  const OnboardingInstallPermissionRequested(),
                                )
                              : widget.onNext,
                          child: Text(
                            isAndroid && !isGranted
                                ? "Allow installation"
                                : "Continue",
                          ),
                        ),
                      ),
                      if (isAndroid && !isGranted)
                        SizedTouchTarget(
                          minimumSize: const .square(48.0),
                          child: TextButton(
                            style: LegacyThemeFactory.createButtonStyle(
                              colorTheme: colorTheme,
                              elevationTheme: elevationTheme,
                              shapeTheme: shapeTheme,
                              stateTheme: stateTheme,
                              typescaleTheme: typescaleTheme,
                              size: .small,
                              color: .text,
                              tapTargetSize: .shrinkWrap,
                            ),
                            onPressed: widget.onNext,
                            child: const Text("Skip for now"),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
