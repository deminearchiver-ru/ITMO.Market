part of 'apps_bloc.dart';

/// Events handled by [AppsBloc].
sealed class const AppsEvent();

/// Base event for full-feed load transitions processed through a single
/// `restartable()` handler so reloads, refreshes, and category switches cancel
/// each other cleanly.
sealed class const AppsLoadEvent() extends AppsEvent;

/// Loads the first page of applications (optionally scoped to [categorySlug]).
final class const AppsStarted({
  final String? categorySlug,
  final bool forceRefresh = false,
}) extends AppsLoadEvent;

/// Reloads the current feed from `offset = 0`, keeping existing items visible
/// during refresh.
final class const AppsRefreshed() extends AppsLoadEvent;

/// Switches the active category filter (`null` shows all apps) and reloads.
final class const AppsCategoryChanged({final String? categorySlug})
    extends AppsLoadEvent;

/// Fetches the next page of applications when more items are available.
final class const AppsNextPageRequested() extends AppsEvent;

/// Lazily fetches screenshot URLs for an expanded application item.
final class const AppsScreenshotsRequested({required final String appId})
    extends AppsEvent;
