import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/core/widgets/sync_badge.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contact_detail_cubit.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:contacts_manager/features/contacts/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Displays full contact fields, sync state, edit navigation, and delete flow.
class ContactDetailScreen extends StatelessWidget {
  const ContactDetailScreen({
    super.key,
    required this.contactId,
  });

  final String contactId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContactDetailCubit>(
      create: (context) => ContactDetailCubit(
        store: context.read<SampleContactsStore>(),
        contactsListBloc: context.read<ContactsListBloc>(),
      )..loadContact(contactId),
      child: _ContactDetailView(contactId: contactId),
    );
  }
}

class _ContactDetailView extends StatelessWidget {
  const _ContactDetailView({required this.contactId});

  final String contactId;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactDetailCubit, ContactDetailState>(
      listener: (context, state) {
        if (state is ContactDetailDeleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'DELETED: ${state.deletedContact.fullName.toUpperCase()}',
              ),
            ),
          );

          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        } else if (state is ContactDetailError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CONTACT // DETAIL'),
        ),
        body: BlocBuilder<ContactDetailCubit, ContactDetailState>(
          builder: (context, state) {
            return switch (state) {
              ContactDetailInitial() ||
              ContactDetailLoading() =>
                const BlockLoadingView(message: 'LOADING CONTACT...'),
              ContactDetailNotFound(:final contactId) => BlockEmptyView(
                  tag: 'NOT FOUND',
                  title: 'Contact Not Found',
                  subtitle:
                      'Record #$contactId could not be located in the local directory.',
                  actionLabel: 'BACK TO CONTACTS',
                  onAction: () => context.go('/'),
                ),
              ContactDetailError(:final message) => BlockErrorView(
                  title: 'Could Not Load Contact',
                  message: message,
                  onRetry: () => context
                      .read<ContactDetailCubit>()
                      .loadContact(contactId),
                ),
              ContactDetailLoaded(:final contact) =>
                _ContactDetailBody(contact: contact),
              ContactDetailDeleted() => const SizedBox.shrink(),
            };
          },
        ),
      ),
    );
  }
}

class _ContactDetailBody extends StatelessWidget {
  const _ContactDetailBody({required this.contact});

  final Contact contact;

  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await showDeleteConfirmationDialog(
      context,
      contact: contact,
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<ContactDetailCubit>().deleteContact();
  }

  Future<void> _handleEdit(BuildContext context) async {
    await context.push('/contact/${contact.id}/edit');
    if (context.mounted) {
      context.read<ContactDetailCubit>().loadContact(contact.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeaderCard(contact: contact),
            if (contact.syncStatus != SyncStatus.synced) ...[
              const SizedBox(height: 12),
              _SyncNoticeBanner(status: contact.syncStatus),
            ],
            const SizedBox(height: 16),
            _InfoTable(contact: contact),
            const SizedBox(height: 20),
            BlockButton(
              label: 'EDIT CONTACT',
              icon: Icons.edit_outlined,
              variant: BlockButtonVariant.primary,
              onPressed: () => _handleEdit(context),
            ),
            const SizedBox(height: 12),
            BlockButton(
              label: 'DELETE CONTACT',
              icon: Icons.delete_outline,
              variant: BlockButtonVariant.danger,
              onPressed: () => _handleDelete(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.borderStrong, width: 1.5),
        borderRadius: BorderRadius.zero,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              border: Border.all(color: AppColors.accent, width: 1.5),
              borderRadius: BorderRadius.zero,
            ),
            child: Text(
              contact.initials,
              style: AppTextStyles.monoBody.copyWith(
                color: AppColors.accent,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.fullName,
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SyncBadge(status: contact.syncStatus),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        border: Border.all(color: AppColors.border, width: 1),
                        borderRadius: BorderRadius.zero,
                      ),
                      child: Text(
                        'ID: ${contact.id}',
                        style: AppTextStyles.monoCaption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncNoticeBanner extends StatelessWidget {
  const _SyncNoticeBanner({required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final isFailed = status == SyncStatus.failed;
    final borderColor = isFailed ? AppColors.failed : AppColors.pending;
    final message = isFailed
        ? 'Sync failed. Local changes are preserved and awaiting retry.'
        : 'Saved locally. Queued for remote sync when connected.';

    // TODO(developer): Add a "RETRY SYNC" button here wired to
    // `ContactsRepository.retrySyncContact(contact.id)` in Day 2+.
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.zero,
      ),
      child: Text(
        message,
        style: AppTextStyles.bodySecondary.copyWith(color: borderColor),
      ),
    );
  }
}

class _InfoTable extends StatelessWidget {
  const _InfoTable({required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border, width: 1.5),
        borderRadius: BorderRadius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow(label: 'EMAIL', value: contact.email),
          const Divider(),
          _InfoRow(label: 'PHONE', value: contact.phone, isMono: true),
          const Divider(),
          _InfoRow(
            label: 'CITY',
            value: contact.city.isEmpty ? '—' : contact.city,
          ),
          const Divider(),
          _InfoRow(
            label: 'SYNC STATUS',
            value: contact.syncStatus.label,
            isMono: true,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isMono = false,
  });

  final String label;
  final String value;
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.monoLabel),
          const SizedBox(height: 6),
          SelectableText(
            value,
            style: isMono ? AppTextStyles.monoBody : AppTextStyles.body,
          ),
        ],
      ),
    );
  }
}
