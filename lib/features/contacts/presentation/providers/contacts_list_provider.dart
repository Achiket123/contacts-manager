import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/sample_contacts.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/search_query_provider.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pagination & UI state for the contacts directory screen.
class ContactsListState extends Equatable {
  const ContactsListState({
    this.contacts = const <Contact>[],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.hasMore = true,
    this.currentPage = 0,
    this.totalCount = 0,
    this.errorMessage,
    this.paginationErrorMessage,
  });

  final List<Contact> contacts;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final bool hasMore;
  final int currentPage;
  final int totalCount;
  final String? errorMessage;
  final String? paginationErrorMessage;

  ContactsListState copyWith({
    List<Contact>? contacts,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isRefreshing,
    bool? hasMore,
    int? currentPage,
    int? totalCount,
    String? errorMessage,
    bool clearError = false,
    String? paginationErrorMessage,
    bool clearPaginationError = false,
  }) {
    return ContactsListState(
      contacts: contacts ?? this.contacts,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      paginationErrorMessage: clearPaginationError
          ? null
          : (paginationErrorMessage ?? this.paginationErrorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        contacts,
        isLoading,
        isLoadingMore,
        isRefreshing,
        hasMore,
        currentPage,
        totalCount,
        errorMessage,
        paginationErrorMessage,
      ];
}

/// Manages paginated contacts list state.
///
/// TODO(developer): Replace `_sampleStore` and simulated delays with
/// `ContactsRepository` (watching Drift local DB stream + paging remote API).
class ContactsListNotifier extends Notifier<ContactsListState> {
  static const int pageSize = 12;

  // TODO(developer): Remove in-memory sample store when data layer is ready.
  final List<Contact> _sampleStore = List<Contact>.from(sampleContacts);
  int _nextLocalId = 1000;
  int _activeToken = 0;

  @override
  ContactsListState build() {
    final query = ref.watch(searchQueryProvider);
    final token = ++_activeToken;

    ref.onDispose(() {
      _activeToken++;
    });

    Future.microtask(() => _loadFirstPage(token: token, query: query));
    return const ContactsListState(isLoading: true);
  }

  List<Contact> _filteredContacts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return List<Contact>.unmodifiable(_sampleStore);
    }
    return _sampleStore.where((c) {
      return c.fullName.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  Future<void> _loadFirstPage({
    required int token,
    required String query,
  }) async {
    // TODO(developer): Replace with `repository.fetchContactsPage(limit: pageSize, skip: 0, query: query)`.
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (token != _activeToken) return;

    final matched = _filteredContacts(query);
    final firstPage = matched.take(pageSize).toList(growable: false);

    state = ContactsListState(
      contacts: firstPage,
      isLoading: false,
      isLoadingMore: false,
      isRefreshing: false,
      hasMore: firstPage.length < matched.length,
      currentPage: 1,
      totalCount: matched.length,
    );
  }

  /// Pull-to-refresh handler.
  Future<void> refresh() async {
    if (state.isLoading) return;
    final token = _activeToken;
    final query = ref.read(searchQueryProvider);

    state = state.copyWith(
      isRefreshing: true,
      clearError: true,
      clearPaginationError: true,
    );

    // TODO(developer): Replace with `repository.refreshContacts(query: query)`.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (token != _activeToken) return;

    final matched = _filteredContacts(query);
    final firstPage = matched.take(pageSize).toList(growable: false);

    state = ContactsListState(
      contacts: firstPage,
      isLoading: false,
      isLoadingMore: false,
      isRefreshing: false,
      hasMore: firstPage.length < matched.length,
      currentPage: 1,
      totalCount: matched.length,
    );
  }

  /// Retries loading after an error state.
  Future<void> retry() async {
    final token = ++_activeToken;
    final query = ref.read(searchQueryProvider);
    state = const ContactsListState(isLoading: true);
    await _loadFirstPage(token: token, query: query);
  }

  /// Loads the next page for infinite scroll.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }

    final token = _activeToken;
    final query = ref.read(searchQueryProvider);
    state = state.copyWith(
      isLoadingMore: true,
      clearPaginationError: true,
    );

    // TODO(developer): Replace with `repository.fetchContactsPage(limit: pageSize, skip: state.contacts.length, query: query)`.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (token != _activeToken) return;

    final matched = _filteredContacts(query);
    final nextItems = matched
        .skip(state.contacts.length)
        .take(pageSize)
        .toList(growable: false);
    final combined = <Contact>[...state.contacts, ...nextItems];

    state = state.copyWith(
      contacts: combined,
      isLoadingMore: false,
      hasMore: combined.length < matched.length,
      currentPage: state.currentPage + 1,
      totalCount: matched.length,
    );
  }

  /// Looks up a contact by [id] across loaded or sample records.
  ///
  /// TODO(developer): Replace with `repository.getContactById(id)`.
  Contact? findById(String id) {
    for (final contact in state.contacts) {
      if (contact.id == id) return contact;
    }
    for (final contact in _sampleStore) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  /// Creates or updates a contact in the in-memory sample store and marks it
  /// [SyncStatus.pending].
  ///
  /// TODO(developer): Replace with `repository.createContact` /
  /// `repository.updateContact`.
  Contact saveContact({
    String? existingId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String city,
  }) {
    final trimmedFirst = firstName.trim();
    final trimmedLast = lastName.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final trimmedCity = city.trim();

    late final Contact saved;
    if (existingId != null) {
      final index = _sampleStore.indexWhere((c) => c.id == existingId);
      final existing = index >= 0 ? _sampleStore[index] : null;
      saved = Contact(
        id: existingId,
        firstName: trimmedFirst,
        lastName: trimmedLast,
        email: trimmedEmail,
        phone: trimmedPhone,
        imageUrl: existing?.imageUrl,
        city: trimmedCity,
        syncStatus: SyncStatus.pending,
      );
      if (index >= 0) {
        _sampleStore[index] = saved;
      } else {
        _sampleStore.insert(0, saved);
      }
    } else {
      final newId = 'local-${_nextLocalId++}';
      saved = Contact(
        id: newId,
        firstName: trimmedFirst,
        lastName: trimmedLast,
        email: trimmedEmail,
        phone: trimmedPhone,
        city: trimmedCity,
        syncStatus: SyncStatus.pending,
      );
      _sampleStore.insert(0, saved);
    }

    _reapplyVisibleSlice();
    return saved;
  }

  /// Deletes a contact by [id] from the in-memory sample store.
  ///
  /// TODO(developer): Replace with `repository.deleteContact(id)`.
  void deleteContact(String id) {
    _sampleStore.removeWhere((c) => c.id == id);
    _reapplyVisibleSlice();
  }

  void _reapplyVisibleSlice() {
    final query = ref.read(searchQueryProvider);
    final matched = _filteredContacts(query);
    final currentVisibleCount =
        state.contacts.length < pageSize ? pageSize : state.contacts.length;
    final updatedVisible =
        matched.take(currentVisibleCount).toList(growable: false);

    state = state.copyWith(
      contacts: updatedVisible,
      hasMore: updatedVisible.length < matched.length,
      totalCount: matched.length,
    );
  }
}

final contactsListProvider =
    NotifierProvider<ContactsListNotifier, ContactsListState>(
  ContactsListNotifier.new,
);
