part of 'onboarding_bloc.dart';

/// State managed by [OnboardingBloc].
@freezed
abstract class OnboardingState with _$OnboardingState {
  const new _();

  const factory({
    @Default(<Uri>[]) List<Uri> iconUris,
    @Default(false) bool iconsLoaded,
    @Default(false) bool isAndroidPermissionsSupported,
    @Default(false) bool canRequestPackageInstalls,
    @Default(true) bool canPostNotifications,
  }) = _OnboardingState;

  /// Whether installation permission is satisfied (either granted on Android
  /// or not applicable on non-Android platforms).
  bool get hasInstallPermission =>
      !isAndroidPermissionsSupported || canRequestPackageInstalls;

  /// Whether notification permission for background download progress is
  /// satisfied (either granted on Android or not applicable elsewhere).
  bool get hasNotificationPermission =>
      !isAndroidPermissionsSupported || canPostNotifications;
}
