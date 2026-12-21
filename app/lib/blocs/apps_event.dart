part of 'apps_bloc.dart';

/// Events handled by [AppsBloc].
sealed class const AppsEvent();

/// Loads the first page of applications (optionally scoped to [categorySlug]).
final class const AppsStarted({final String? categorySlug}) extends AppsEvent;

/// Reloads the current feed from `offset = 0`, keeping existing items visible
/// during refresh.
final class const AppsRefreshed() extends AppsEvent;

/// Fetches the next page of applications when more items are available.
final class const AppsNextPageRequested() extends AppsEvent;

/// Switches the active category filter (`null` shows all apps) and reloads.
final class const AppsCategoryChanged({final String? categorySlug})
    extends AppsEvent;
