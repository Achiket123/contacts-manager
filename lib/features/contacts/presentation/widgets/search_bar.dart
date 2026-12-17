import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Top search bar wired to [ContactsListBloc] (350ms debounced updates).
class ContactsSearchBar extends StatefulWidget {
  const ContactsSearchBar({super.key});

  @override
  State<ContactsSearchBar> createState() => _ContactsSearchBarState();
}

class _ContactsSearchBarState extends State<ContactsSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<ContactsListBloc>().state.searchQuery;
    _controller = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _controller.clear();
    context.read<ContactsListBloc>().add(const ContactsListSearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    // Sync input text if query is cleared externally (e.g., empty-state button).
    return BlocListener<ContactsListBloc, ContactsListState>(
      listenWhen: (previous, current) =>
          previous.searchQuery != current.searchQuery,
      listener: (context, state) {
        if (state.searchQuery.isEmpty && _controller.text.isNotEmpty) {
          _controller.clear();
        }
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(
            bottom: BorderSide(color: AppColors.border, width: 1.5),
          ),
        ),
        child: TextField(
          controller: _controller,
          onChanged: (value) => context
              .read<ContactsListBloc>()
              .add(ContactsListSearchQueryChanged(value)),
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
      ),
    );
  }
}
