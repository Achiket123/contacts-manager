import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/contact_tile.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/loading_footer.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/search_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Main contacts directory screen with debounced search, infinite scroll,
/// pull-to-refresh, and distinct loading/empty/error states.
class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<ContactsListBloc>().add(const ContactsListLoadNextPage());
    }
  }

  Future<void> _handleRefresh() async {
    final bloc = context.read<ContactsListBloc>();
    if (bloc.state is ContactsListInitial ||
        bloc.state is ContactsListLoading) {
      return;
    }

    bloc.add(const ContactsListRefreshed());
    try {
      await bloc.stream.firstWhere((state) {
        return switch (state) {
          ContactsListLoaded(:final isRefreshing) => !isRefreshing,
          ContactsListEmpty(:final isRefreshing) => !isRefreshing,
          ContactsListError(:final isRefreshing) => !isRefreshing,
          ContactsListInitial() || ContactsListLoading() => false,
        };
      });
    } on StateError {
      // Bloc closed before refresh completed.
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactsListBloc, ContactsListState>(
      builder: (context, listState) {
        final int? badgeCount = switch (listState) {
          ContactsListLoaded(:final totalCount) => totalCount,
          ContactsListEmpty() => 0,
          ContactsListInitial() ||
          ContactsListLoading() ||
          ContactsListError() =>
            null,
        };

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Flexible(
                  child: Text(
                    'CONTACTS',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (badgeCount != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      border: Border.all(color: AppColors.border, width: 1),
                      borderRadius: BorderRadius.zero,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: AppTextStyles.monoCaption.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                child: Material(
                  color: AppColors.accent,
                  child: InkWell(
                    onTap: () => context.push('/contact/new'),
                    borderRadius: BorderRadius.zero,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.accent, width: 1.5),
                        borderRadius: BorderRadius.zero,
                      ),
                      child: Text(
                        '+ NEW',
                        style: AppTextStyles.button.copyWith(
                          color: AppColors.onAccent,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              const ContactsSearchBar(),
              Expanded(
                child: _buildBody(
                  context: context,
                  listState: listState,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ContactsListState listState,
  }) {
    switch (listState) {
      case ContactsListInitial():
      case ContactsListLoading():
        return const BlockLoadingView();

      case ContactsListError(:final message):
        return _buildScrollableRefreshState(
          onRefresh: _handleRefresh,
          child: BlockErrorView(
            title: 'Could Not Load Contacts',
            message: message,
            onRetry: () => context
                .read<ContactsListBloc>()
                .add(const ContactsListLoadFirstPage()),
          ),
        );

      case ContactsListEmpty(:final searchQuery):
        final hasQuery = searchQuery.isNotEmpty;
        return _buildScrollableRefreshState(
          onRefresh: _handleRefresh,
          child: BlockEmptyView(
            tag: hasQuery ? 'NO MATCHES' : 'EMPTY DIRECTORY',
            title: hasQuery ? 'No Matching Contacts' : 'No Contacts Yet',
            subtitle: hasQuery
                ? 'No contacts matched "$searchQuery". Clear search to view all records.'
                : 'Add your first contact locally or pull down to refresh.',
            actionLabel: hasQuery ? 'CLEAR SEARCH' : 'NEW CONTACT',
            onAction: hasQuery
                ? () => context
                    .read<ContactsListBloc>()
                    .add(const ContactsListSearchCleared())
                : () => context.push('/contact/new'),
          ),
        );

      case ContactsListLoaded(
          :final contacts,
          :final hasMore,
          :final isLoadingMore,
          :final paginationErrorMessage,
        ):
        return RefreshIndicator(
          backgroundColor: AppColors.surfaceElevated,
          color: AppColors.accent,
          onRefresh: _handleRefresh,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: contacts.length + 1,
            itemBuilder: (context, index) {
              if (index == contacts.length) {
                return LoadingFooter(
                  isLoadingMore: isLoadingMore,
                  hasMore: hasMore,
                  totalLoaded: contacts.length,
                  errorMessage: paginationErrorMessage,
                  onRetry: () => context
                      .read<ContactsListBloc>()
                      .add(const ContactsListLoadNextPage()),
                );
              }

              final contact = contacts[index];
              return ContactTile(
                contact: contact,
                onTap: () => context.push('/contact/${contact.id}'),
              );
            },
          ),
        );
    }
  }

  /// Wraps empty/error views so pull-to-refresh works and large text scaling
  /// remains scrollable without vertical overflow.
  Widget _buildScrollableRefreshState({
    required Future<void> Function() onRefresh,
    required Widget child,
  }) {
    return RefreshIndicator(
      backgroundColor: AppColors.surfaceElevated,
      color: AppColors.accent,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
