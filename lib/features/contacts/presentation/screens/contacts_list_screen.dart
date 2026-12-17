import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contacts_list_provider.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/search_query_provider.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/contact_tile.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/loading_footer.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/search_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Main contacts directory screen with debounced search, infinite scroll,
/// pull-to-refresh, and distinct loading/empty/error states.
class ContactsListScreen extends ConsumerStatefulWidget {
  const ContactsListScreen({super.key});

  @override
  ConsumerState<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends ConsumerState<ContactsListScreen> {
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
      ref.read(contactsListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(contactsListProvider);
    final activeQuery = ref.watch(searchQueryProvider);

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
            if (!listState.isLoading) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  border: Border.all(color: AppColors.border, width: 1),
                  borderRadius: BorderRadius.zero,
                ),
                child: Text(
                  '${listState.totalCount}',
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
              activeQuery: activeQuery,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ContactsListState listState,
    required String activeQuery,
  }) {
    if (listState.isLoading && listState.contacts.isEmpty) {
      return const BlockLoadingView();
    }

    if (listState.errorMessage != null && listState.contacts.isEmpty) {
      return _buildScrollableRefreshState(
        onRefresh: () => ref.read(contactsListProvider.notifier).refresh(),
        child: BlockErrorView(
          title: 'Could Not Load Contacts',
          message: listState.errorMessage!,
          onRetry: () => ref.read(contactsListProvider.notifier).retry(),
        ),
      );
    }

    if (listState.contacts.isEmpty) {
      final hasQuery = activeQuery.isNotEmpty;
      return _buildScrollableRefreshState(
        onRefresh: () => ref.read(contactsListProvider.notifier).refresh(),
        child: BlockEmptyView(
          tag: hasQuery ? 'NO MATCHES' : 'EMPTY DIRECTORY',
          title: hasQuery ? 'No Matching Contacts' : 'No Contacts Yet',
          subtitle: hasQuery
              ? 'No contacts matched "$activeQuery". Clear search to view all records.'
              : 'Add your first contact locally or pull down to refresh.',
          actionLabel: hasQuery ? 'CLEAR SEARCH' : 'NEW CONTACT',
          onAction: hasQuery
              ? () => ref.read(searchQueryProvider.notifier).clear()
              : () => context.push('/contact/new'),
        ),
      );
    }

    return RefreshIndicator(
      backgroundColor: AppColors.surfaceElevated,
      color: AppColors.accent,
      onRefresh: () => ref.read(contactsListProvider.notifier).refresh(),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: listState.contacts.length + 1,
        itemBuilder: (context, index) {
          if (index == listState.contacts.length) {
            return LoadingFooter(
              isLoadingMore: listState.isLoadingMore,
              hasMore: listState.hasMore,
              totalLoaded: listState.contacts.length,
              errorMessage: listState.paginationErrorMessage,
              onRetry: () => ref.read(contactsListProvider.notifier).loadMore(),
            );
          }

          final contact = listState.contacts[index];
          return ContactTile(
            contact: contact,
            onTap: () => context.push('/contact/${contact.id}'),
          );
        },
      ),
    );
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
