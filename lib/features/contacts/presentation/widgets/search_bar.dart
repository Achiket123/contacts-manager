import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/search_query_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Top search bar wired to [searchQueryProvider] (350ms debounced updates).
class ContactsSearchBar extends ConsumerStatefulWidget {
  const ContactsSearchBar({super.key});

  @override
  ConsumerState<ContactsSearchBar> createState() => _ContactsSearchBarState();
}

class _ContactsSearchBarState extends ConsumerState<ContactsSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    // Sync input text if query is cleared externally (e.g., empty-state button).
    ref.listen<String>(searchQueryProvider, (previous, next) {
      if (next.isEmpty && _controller.text.isNotEmpty) {
        _controller.clear();
      }
    });

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1.5),
        ),
      ),
      child: TextField(
        controller: _controller,
        onChanged: (value) =>
            ref.read(searchQueryProvider.notifier).updateQuery(value),
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body,
        cursorColor: AppColors.accent,
        decoration: InputDecoration(
          hintText: 'Search name, email, phone, city...',
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: AppColors.textSecondary,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                onPressed: _clearSearch,
                tooltip: 'Clear search',
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
