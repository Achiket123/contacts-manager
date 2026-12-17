part of 'contacts_list_bloc.dart';

/// Base UI & pagination state for [ContactsListBloc].
///
/// State transitions:
/// - [ContactsListInitial] -> [ContactsListLoading] -> [ContactsListLoaded] | [ContactsListEmpty] | [ContactsListError]
/// - [ContactsListLoaded] (`hasMore: true`) -> [ContactsListLoaded] (`isLoadingMore: true`) -> updated [ContactsListLoaded]
sealed class ContactsListState extends Equatable {
  const ContactsListState({this.searchQuery = ''});

  /// Normalized active search query associated with this state.
  final String searchQuery;

  @override
  List<Object?> get props => <Object?>[searchQuery];
}

/// Initial state before the first page load has started.
final class ContactsListInitial extends ContactsListState {
  const ContactsListInitial({super.searchQuery});
}

/// Full-area loading state while fetching the first page of contacts.
final class ContactsListLoading extends ContactsListState {
  const ContactsListLoading({super.searchQuery});
}

/// Loaded directory state with paginated contacts, infinite-scroll flags, and refresh status.
final class ContactsListLoaded extends ContactsListState {
  const ContactsListLoaded({
    required this.contacts,
    required this.hasMore,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.currentPage = 1,
    required this.totalCount,
    this.paginationErrorMessage,
    super.searchQuery,
  });

  final List<Contact> contacts;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final int currentPage;
  final int totalCount;
  final String? paginationErrorMessage;

  ContactsListLoaded copyWith({
    List<Contact>? contacts,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    int? currentPage,
    int? totalCount,
    String? paginationErrorMessage,
    bool clearPaginationError = false,
    String? searchQuery,
  }) {
    return ContactsListLoaded(
      contacts: contacts ?? this.contacts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
      paginationErrorMessage: clearPaginationError
          ? null
          : (paginationErrorMessage ?? this.paginationErrorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        contacts,
        hasMore,
        isLoadingMore,
        isRefreshing,
        currentPage,
        totalCount,
        paginationErrorMessage,
        searchQuery,
      ];
}

/// Empty state when no contacts exist or match [searchQuery].
final class ContactsListEmpty extends ContactsListState {
  const ContactsListEmpty({
    super.searchQuery,
    this.isRefreshing = false,
  });

  final bool isRefreshing;

  ContactsListEmpty copyWith({
    String? searchQuery,
    bool? isRefreshing,
  }) {
    return ContactsListEmpty(
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => <Object?>[searchQuery, isRefreshing];
}

/// Error state when loading the first page fails.
final class ContactsListError extends ContactsListState {
  const ContactsListError({
    required this.message,
    super.searchQuery,
    this.isRefreshing = false,
  });

  final String message;
  final bool isRefreshing;

  ContactsListError copyWith({
    String? message,
    String? searchQuery,
    bool? isRefreshing,
  }) {
    return ContactsListError(
      message: message ?? this.message,
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => <Object?>[message, searchQuery, isRefreshing];
}
