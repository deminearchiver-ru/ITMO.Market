part of 'app_search_bloc.dart';

/// Base event handled by [AppSearchBloc].
sealed class const AppSearchEvent();

/// Base event for search query transitions processed through the debounced /
/// restartable pipeline so newer queries, submissions, retries, and clears
/// always cancel older in-flight or pending searches.
sealed class const AppSearchQueryEvent() extends AppSearchEvent;

/// Fired as the user types in the search input (debounced unless cleared).
final class const AppSearchQueryChanged({required final String query})
    extends AppSearchQueryEvent;

/// Fired when the user explicitly submits the search query or taps a
/// suggestion (executes immediately without debounce).
final class const AppSearchSubmitted({required final String query})
    extends AppSearchQueryEvent;

/// Clears the active search query and results immediately.
final class const AppSearchCleared() extends AppSearchQueryEvent;

/// Retries the current non-empty search query after a failure.
final class const AppSearchRetried() extends AppSearchQueryEvent;

/// Loads the next page of search results (droppable).
final class const AppSearchNextPageRequested() extends AppSearchEvent;

/// Removes a single entry from in-session recent queries.
final class const AppSearchRecentQueryRemoved({required final String query})
    extends AppSearchEvent;

/// Clears all in-session recent search queries.
final class const AppSearchRecentQueriesCleared() extends AppSearchEvent;
