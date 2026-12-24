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
        "Не требуется на этом устройстве",
      ),
      (true, true) => (
        colorTheme.secondaryContainer,
        colorTheme.onSecondaryContainer,
        MaterialSymbols.check_circle_rounded,
        "Разрешение предоставлено",
      ),
      (true, false) => (
        colorTheme.tertiaryContainer,
        colorTheme.onTertiaryContainer,
        MaterialSymbols.pending_rounded,
        "Требуется разрешение",
      ),
    };

    return Scaffold(
      body: Flex.vertical(
        crossAxisAlignment: .stretch,
        children: [
          Flexible.tight(
            child: CustomScrollView(
              slivers: [
                SliverAppBar.mediumFlexible(
                  leading: AppBarBackButton(onPressed: widget.onBack),
                  title: const Text("Разрешения"),
                  subtitle: const Text(
                    "Необходимо для прямой установки приложений",
                  ),
                ),
                SliverPadding(
                  padding: .fromLTRB(
                    padding.left + 16.0,
                    8.0,
                    padding.right + 16.0,
                    16.0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Flex.vertical(
                      mainAxisSize: .min,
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
                                            color:
                                                colorTheme.onPrimaryContainer,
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
                                            "Установка неизвестных приложений",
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
                                                    style: typescaleTheme
                                                        .labelSmall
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
                                  "ITMO.Market скачивает подписанные "
                                  "APK-сборки напрямую с серверов ИТМО и "
                                  "передаёт их системному установщику Android. "
                                  "Это разрешение позволит устанавливать и "
                                  "обновлять университетские приложения без "
                                  "препятствий.",
                                  style: typescaleTheme.bodyMedium.toTextStyle(
                                    color: colorTheme.onSurfaceVariant,
                                  ),
                                ),
                                if (isAndroid && !isGranted)
                                  SizedTouchTarget(
                                    minimumSize: const .square(48.0),
                                    child: FilledButton(
                                      style:
                                          LegacyThemeFactory.createButtonStyle(
                                            colorTheme: colorTheme,
                                            elevationTheme: elevationTheme,
                                            shapeTheme: shapeTheme,
                                            stateTheme: stateTheme,
                                            typescaleTheme: typescaleTheme,
                                            size: .small,
                                            color: .tonal,
                                            tapTargetSize: .shrinkWrap,
                                          ),
                                      onPressed: () =>
                                          context.read<OnboardingBloc>().add(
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
                                          Text("Открыть настройки Android"),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (isAndroid) ...[
                          const SizedBox(height: 12.0),
                          _NotificationPermissionCard(
                            granted: state.hasNotificationPermission,
                            onRequestPermission: () =>
                                context.read<OnboardingBloc>().add(
                                  const OnboardingNotificationPermissionRequested(),
                                ),
                          ),
                        ],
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
                                child: const Text(
                                  "Политика конфиденциальности",
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: .fromLTRB(
              padding.left + 16.0,
              8.0,
              padding.right + 16.0,
              padding.bottom + 16.0,
            ),
            child: Flex.vertical(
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
                          ? "Разрешить установку"
                          : "Продолжить",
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
                      child: const Text("Пропустить"),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class const _NotificationPermissionCard({
  required final bool granted,
  required final VoidCallback onRequestPermission,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ColorTheme.of(context);
    final elevationTheme = ElevationTheme.of(context);
    final shapeTheme = ShapeTheme.of(context);
    final stateTheme = StateTheme.of(context);
    final typescaleTheme = TypescaleTheme.of(context);

    final (statusBgColor, statusFgColor, statusIcon, statusLabel) = granted
        ? (
            colorTheme.secondaryContainer,
            colorTheme.onSecondaryContainer,
            MaterialSymbols.check_circle_rounded,
            "Уведомления включены",
          )
        : (
            colorTheme.surfaceContainerHigh,
            colorTheme.onSurfaceVariant,
            MaterialSymbols.notifications_rounded,
            "Рекомендуется",
          );

    return Surface(
      clipBehavior: .antiAlias,
      color: colorTheme.surface,
      shape: shapeTheme.applyCorner(corner: shapeTheme.cornerExtraLarge),
      child: Padding(
        padding: const .all(20.0),
        child: Flex.vertical(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 14.0,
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
                      polygon: MaterialShapes.softBurst,
                    ),
                    color: colorTheme.secondaryContainer,
                    child: Align.center(
                      child: Icon(
                        granted
                            ? MaterialSymbols.notifications_active_rounded
                            : MaterialSymbols.notifications_rounded,
                        size: 24.0,
                        opticalSize: 24.0,
                        color: colorTheme.onSecondaryContainer,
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
                        "Уведомления о скачивании",
                        style: typescaleTheme.titleMediumEmphasized.toTextStyle(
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
                                style: typescaleTheme.labelSmall.toTextStyle(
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
              "Отображает прогресс и уведомления о завершении, пока "
              "ITMO.Market скачивает обновления APK в фоне.",
              style: typescaleTheme.bodyMedium.toTextStyle(
                color: colorTheme.onSurfaceVariant,
              ),
            ),
            if (!granted)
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
                  onPressed: onRequestPermission,
                  child: const Flex.horizontal(
                    mainAxisSize: .min,
                    spacing: 8.0,
                    children: [
                      Icon(
                        MaterialSymbols.notifications_active_rounded,
                        size: 18.0,
                        opticalSize: 20.0,
                      ),
                      Text("Разрешить уведомления"),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
