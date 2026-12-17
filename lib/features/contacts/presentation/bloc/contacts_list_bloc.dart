import 'dart:async';

import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'contacts_list_event.dart';
part 'contacts_list_state.dart';

/// Manages paginated contacts list state, pull-to-refresh, and 350ms debounced search.
///
/// Event/state flow:
/// 1. [ContactsListLoadFirstPage] -> [ContactsListLoading] -> [ContactsListLoaded] | [ContactsListEmpty] | [ContactsListError]
/// 2. [ContactsListLoadNextPage] -> [ContactsListLoaded] (`isLoadingMore: true`) -> appends next page
/// 3. [ContactsListRefreshed] -> preserves visible state with `isRefreshing: true` -> reloads first page
/// 4. [ContactsListSearchQueryChanged] -> 350ms [Timer] debounce -> [_ContactsListSearchDebounced] -> reloads first page
/// 5. [ContactsListSearchCleared] -> cancels debounce timer immediately -> resets query -> reloads first page
/// 6. [ContactsListDataSynced] -> re-slices current visible records after detail/form mutations
///
/// TODO(developer): Replace [SampleContactsStore] and simulated delays with
/// `ContactsRepository` (watching Drift local DB stream + paging remote API).
class ContactsListBloc extends Bloc<ContactsListEvent, ContactsListState> {
  ContactsListBloc({
    required SampleContactsStore store,
  })  : _store = store,
        super(const ContactsListInitial()) {
    on<ContactsListLoadFirstPage>(_onLoadFirstPage);
    on<ContactsListLoadNextPage>(_onLoadNextPage);
    on<ContactsListRefreshed>(_onRefreshed);
    on<ContactsListSearchQueryChanged>(_onSearchQueryChanged);
    on<ContactsListSearchCleared>(_onSearchCleared);
    on<_ContactsListSearchDebounced>(_onSearchDebounced);
    on<ContactsListDataSynced>(_onDataSynced);
  }

  static const int pageSize = 12;
  static const Duration searchDebounceDuration = Duration(milliseconds: 350);

  // TODO(developer): Replace in-memory sample store with `ContactsRepository`.
  final SampleContactsStore _store;

  Timer? _searchDebounceTimer;
  String _currentQuery = '';
  int _activeToken = 0;

  Future<void> _onLoadFirstPage(
    ContactsListLoadFirstPage event,
    Emitter<ContactsListState> emit,
  ) async {
    final token = ++_activeToken;
    emit(ContactsListLoading(searchQuery: _currentQuery));
    await _loadFirstPageForToken(
      token: token,
      query: _currentQuery,
      emit: emit,
    );
  }

  Future<void> _loadFirstPageForToken({
    required int token,
    required String query,
    required Emitter<ContactsListState> emit,
  }) async {
    try {
      // TODO(developer): Replace with `repository.fetchContactsPage(limit: pageSize, skip: 0, query: query)`.
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (token != _activeToken || isClosed) return;

      final matched = _store.filter(query);
      if (matched.isEmpty) {
        emit(ContactsListEmpty(searchQuery: query));
        return;
      }

      final firstPage = matched.take(pageSize).toList(growable: false);
      emit(
        ContactsListLoaded(
          contacts: firstPage,
          hasMore: firstPage.length < matched.length,
          isLoadingMore: false,
          isRefreshing: false,
          currentPage: 1,
          totalCount: matched.length,
          searchQuery: query,
        ),
      );
    } catch (error) {
      if (token != _activeToken || isClosed) return;
      emit(
        ContactsListError(
          message: 'Failed to load contacts: $error',
          searchQuery: query,
        ),
      );
    }
  }

  Future<void> _onLoadNextPage(
    ContactsListLoadNextPage event,
    Emitter<ContactsListState> emit,
  ) async {
    final current = state;
    if (current is! ContactsListLoaded ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    final token = _activeToken;
    final query = _currentQuery;

    emit(
      current.copyWith(
        isLoadingMore: true,
        clearPaginationError: true,
      ),
    );

    try {
      // TODO(developer): Replace with `repository.fetchContactsPage(limit: pageSize, skip: current.contacts.length, query: query)`.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (token != _activeToken || isClosed) return;

      final matched = _store.filter(query);
      final nextItems = matched
          .skip(current.contacts.length)
          .take(pageSize)
          .toList(growable: false);
      final combined = <Contact>[...current.contacts, ...nextItems];

      emit(
        current.copyWith(
          contacts: combined,
          isLoadingMore: false,
          hasMore: combined.length < matched.length,
          currentPage: current.currentPage + 1,
          totalCount: matched.length,
          searchQuery: query,
        ),
      );
    } catch (error) {
      if (token != _activeToken || isClosed) return;
      emit(
        current.copyWith(
          isLoadingMore: false,
          paginationErrorMessage: 'Failed to load more contacts: $error',
        ),
      );
    }
  }

  Future<void> _onRefreshed(
    ContactsListRefreshed event,
    Emitter<ContactsListState> emit,
  ) async {
    final current = state;
    if (current is ContactsListInitial || current is ContactsListLoading) {
      return;
    }

    final token = _activeToken;
    final query = _currentQuery;

    switch (current) {
      case ContactsListLoaded():
        emit(
          current.copyWith(
            isRefreshing: true,
            clearPaginationError: true,
          ),
        );
      case ContactsListEmpty():
        emit(current.copyWith(isRefreshing: true));
      case ContactsListError():
        emit(current.copyWith(isRefreshing: true));
      case ContactsListInitial():
      case ContactsListLoading():
        return;
    }

    try {
      // TODO(developer): Replace with `repository.refreshContacts(query: query)`.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (token != _activeToken || isClosed) return;

      final matched = _store.filter(query);
      if (matched.isEmpty) {
        emit(ContactsListEmpty(searchQuery: query));
        return;
      }

      final firstPage = matched.take(pageSize).toList(growable: false);
      emit(
        ContactsListLoaded(
          contacts: firstPage,
          hasMore: firstPage.length < matched.length,
          isLoadingMore: false,
          isRefreshing: false,
          currentPage: 1,
          totalCount: matched.length,
          searchQuery: query,
        ),
      );
    } catch (error) {
      if (token != _activeToken || isClosed) return;
      emit(
        ContactsListError(
          message: 'Failed to refresh contacts: $error',
          searchQuery: query,
        ),
      );
    }
  }

  void _onSearchQueryChanged(
    ContactsListSearchQueryChanged event,
    Emitter<ContactsListState> emit,
  ) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(searchDebounceDuration, () {
      if (!isClosed) {
        add(_ContactsListSearchDebounced(event.query.trim()));
      }
    });
  }

  Future<void> _onSearchDebounced(
    _ContactsListSearchDebounced event,
    Emitter<ContactsListState> emit,
  ) async {
    if (_currentQuery == event.query) return;
    _currentQuery = event.query;
    final token = ++_activeToken;
    emit(ContactsListLoading(searchQuery: _currentQuery));
    await _loadFirstPageForToken(
      token: token,
      query: _currentQuery,
      emit: emit,
    );
  }

  Future<void> _onSearchCleared(
    ContactsListSearchCleared event,
    Emitter<ContactsListState> emit,
  ) async {
    _searchDebounceTimer?.cancel();
    if (_currentQuery.isEmpty) return;
    _currentQuery = '';
    final token = ++_activeToken;
    emit(const ContactsListLoading(searchQuery: ''));
    await _loadFirstPageForToken(
      token: token,
      query: '',
      emit: emit,
    );
  }

  void _onDataSynced(
    ContactsListDataSynced event,
    Emitter<ContactsListState> emit,
  ) {
    final matched = _store.filter(_currentQuery);
    if (matched.isEmpty) {
      emit(ContactsListEmpty(searchQuery: _currentQuery));
      return;
    }

    final current = state;
    final visibleCount = switch (current) {
      ContactsListLoaded(:final contacts) =>
        contacts.length < pageSize ? pageSize : contacts.length,
      _ => pageSize,
    };

    final updatedVisible =
        matched.take(visibleCount).toList(growable: false);

    if (current is ContactsListLoaded) {
      emit(
        current.copyWith(
          contacts: updatedVisible,
          hasMore: updatedVisible.length < matched.length,
          totalCount: matched.length,
          searchQuery: _currentQuery,
        ),
      );
      return;
    }

    emit(
      ContactsListLoaded(
        contacts: updatedVisible,
        hasMore: updatedVisible.length < matched.length,
        currentPage: 1,
        totalCount: matched.length,
        searchQuery: _currentQuery,
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounceTimer?.cancel();
    _activeToken++;
    return super.close();
  }
}
