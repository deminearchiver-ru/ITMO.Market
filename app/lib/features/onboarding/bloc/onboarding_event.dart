part of 'onboarding_bloc.dart';

/// Events handled by [OnboardingBloc].
sealed class const OnboardingEvent();

/// Initializes onboarding by loading app icons for the welcome grid and
/// reading the current installation permission status.
final class const OnboardingStarted() extends OnboardingEvent;

/// Re-queries Android installation permission status (for example when
/// returning from system Settings).
final class const OnboardingPermissionStatusRefreshed() extends OnboardingEvent;

/// Opens Android's "Install unknown apps" system settings screen for this app.
final class const OnboardingInstallPermissionRequested()
    extends OnboardingEvent;

/// Requests Android 13+ notification permission for background download
/// progress notifications.
final class const OnboardingNotificationPermissionRequested()
    extends OnboardingEvent;
