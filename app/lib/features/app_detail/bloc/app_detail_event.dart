part of 'app_detail_bloc.dart';

/// Events handled by [AppDetailBloc].
sealed class const AppDetailEvent();

/// Load and refresh events processed with a `restartable` transformer so newer
/// loads cancel any superseded in-flight request.
sealed class const AppDetailLoadEvent() extends AppDetailEvent;

/// Loads full details, category metadata, icon availability, screenshots, and
/// latest builds for [appId].
///
/// Provide [initialApp] (and optionally [initialCategory]) when navigating
/// from a catalog item so header metadata is visible immediately while
/// secondary details load.
final class const AppDetailStarted({
  required final String appId,
  final AppInfo? initialApp,
  final AppCategory? initialCategory,
  final List<String> preferredArchitectures = const [],
}) extends AppDetailLoadEvent;

/// Reloads all details for the currently active `appId`, preserving existing
/// content while refreshing.
final class const AppDetailRefreshed() extends AppDetailLoadEvent;

/// Selects a specific build by [buildId] from `AppDetailState.latestBuilds`.
final class const AppDetailBuildSelected({required final String buildId})
    extends AppDetailEvent;
