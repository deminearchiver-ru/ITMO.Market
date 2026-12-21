part of 'app_detail_bloc.dart';

/// Events handled by [AppDetailBloc].
sealed class const AppDetailEvent();

/// Loads full details, category metadata, icon availability, screenshots,
/// latest builds, and similar apps for [appId].
///
/// Provide [initialApp] (when navigating from a list item) to show header
/// metadata immediately while secondary details load.
final class const AppDetailStarted({
  required final String appId,
  final AppInfo? initialApp,
  final List<String> preferredArchitectures = const [],
}) extends AppDetailEvent;

/// Reloads all details for the currently active `appId`, preserving existing
/// content while refreshing.
final class const AppDetailRefreshed() extends AppDetailEvent;
