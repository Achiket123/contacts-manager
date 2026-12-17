part of 'contacts_list_bloc.dart';

/// Base event type for [ContactsListBloc].
///
/// Event flow:
/// - [ContactsListLoadFirstPage] -> emits [ContactsListLoading] -> [ContactsListLoaded] / [ContactsListEmpty] / [ContactsListError]
/// - [ContactsListLoadNextPage] -> emits [ContactsListLoaded] (`isLoadingMore: true`) -> appends next slice
/// - [ContactsListRefreshed] -> sets `isRefreshing: true` on current state -> reloads page 1
/// - [ContactsListSearchQueryChanged] -> 350ms debounced -> triggers [_ContactsListSearchDebounced] -> reloads page 1
/// - [ContactsListSearchCleared] -> cancels pending debounce timer -> resets query -> reloads page 1
/// - [ContactsListDataSynced] -> re-slices current store data after create/update/delete mutations
sealed class ContactsListEvent extends Equatable {
  const ContactsListEvent();

  @override
  List<Object?> get props => <Object?>[];
}

/// Requests loading (or retrying) the first page for the active search query.
final class ContactsListLoadFirstPage extends ContactsListEvent {
  const ContactsListLoadFirstPage();
}

/// Requests loading the next page of contacts during infinite scroll.
final class ContactsListLoadNextPage extends ContactsListEvent {
  const ContactsListLoadNextPage();
}

/// Requests a pull-to-refresh reload of the first page.
final class ContactsListRefreshed extends ContactsListEvent {
  const ContactsListRefreshed();
}

/// Dispatched when the user edits the search query; debounced by 350ms inside [ContactsListBloc].
final class ContactsListSearchQueryChanged extends ContactsListEvent {
  const ContactsListSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

/// Immediately clears the active search query and cancels any pending debounce timer.
final class ContactsListSearchCleared extends ContactsListEvent {
  const ContactsListSearchCleared();
}

/// Synchronizes visible list state after a contact is created, updated, or deleted.
final class ContactsListDataSynced extends ContactsListEvent {
  const ContactsListDataSynced();
}

/// Internal event emitted after the 350ms search debounce timer expires.
final class _ContactsListSearchDebounced extends ContactsListEvent {
  const _ContactsListSearchDebounced(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}
