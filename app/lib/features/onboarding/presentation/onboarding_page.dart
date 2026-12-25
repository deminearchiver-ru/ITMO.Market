import 'package:app/data/data.dart';
import 'package:app/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:app/features/onboarding/presentation/onboarding_permissions_step.dart';
import 'package:app/features/onboarding/presentation/onboarding_ready_step.dart';
import 'package:app/features/onboarding/presentation/onboarding_welcome_step.dart';
import 'package:app/flutter.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Multi-step onboarding host managing Welcome -> Permissions -> Ready.
class const OnboardingPage({
  super.key,
  required final VoidCallback onCompleted,
  final VoidCallback? onShown,
  final VoidCallback? onPrivacyPolicyPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => BlocProvider<OnboardingBloc>(
    create: (context) => OnboardingBloc(
      appRepository: context.read<AppRepository>(),
      packageManagerRepository: context.read<PackageManagerRepository>(),
      packageInstallRepository: context.read<PackageInstallRepository>(),
    )..add(const OnboardingStarted()),
    child: _OnboardingFlow(
      onCompleted: onCompleted,
      onShown: onShown,
      onPrivacyPolicyPressed: onPrivacyPolicyPressed,
    ),
  );
}

class const _OnboardingFlow({
  required final VoidCallback onCompleted,
  final VoidCallback? onShown,
  final VoidCallback? onPrivacyPolicyPressed,
}) extends StatefulWidget {
  @override
  State<_OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<_OnboardingFlow> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _OnboardingPopObserver _popObserver;
  bool _canPopNested = false;

  @override
  void initState() {
    super.initState();
    _popObserver = _OnboardingPopObserver(onStackChanged: _syncCanPopNested);
    if (widget.onShown case final onShown?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) onShown();
      });
    }
  }

  void _syncCanPopNested() {
    final canPop = _navigatorKey.currentState?.canPop() ?? false;
    if (canPop == _canPopNested || !mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == .persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final latest = _navigatorKey.currentState?.canPop() ?? false;
        if (latest != _canPopNested) {
          setState(() => _canPopNested = latest);
        }
      });
    } else {
      setState(() => _canPopNested = canPop);
    }
  }

  void _openPermissions() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingPermissionsStep(
          onBack: () => _navigatorKey.currentState?.maybePop(),
          onNext: _openReady,
          onPrivacyPolicyPressed: widget.onPrivacyPolicyPressed,
        ),
      ),
    );
  }

  void _openReady() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingReadyStep(
          onBack: () => _navigatorKey.currentState?.maybePop(),
          onFinish: widget.onCompleted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => NavigatorPopHandler(
    enabled: _canPopNested,
    onPopWithResult: (_) => _navigatorKey.currentState?.maybePop(),
    child: Navigator(
      key: _navigatorKey,
      observers: [_popObserver],
      onGenerateInitialRoutes: (navigator, initialRoute) => [
        MaterialPageRoute<void>(
          builder: (_) => OnboardingWelcomeStep(onNext: _openPermissions),
        ),
      ],
    ),
  );
}

class _OnboardingPopObserver extends NavigatorObserver {
  new({required this.onStackChanged});

  final VoidCallback onStackChanged;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      onStackChanged();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      onStackChanged();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      onStackChanged();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      onStackChanged();
}
