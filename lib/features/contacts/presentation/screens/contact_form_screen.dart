import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:contacts_manager/core/widgets/block_text_field.dart';
import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contact_form_cubit.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Create and Edit screen for a contact record with inline validation and
/// double-tap submission protection.
class ContactFormScreen extends StatelessWidget {
  const ContactFormScreen({
    super.key,
    this.contactId,
  });

  final String? contactId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ContactFormCubit>(
      create: (context) => ContactFormCubit(
        store: context.read<SampleContactsStore>(),
        contactsListBloc: context.read<ContactsListBloc>(),
      )..initialize(contactId: contactId),
      child: _ContactFormView(contactId: contactId),
    );
  }
}

class _ContactFormView extends StatefulWidget {
  const _ContactFormView({this.contactId});

  final String? contactId;

  bool get isEditMode => contactId != null;

  @override
  State<_ContactFormView> createState() => _ContactFormViewState();
}

class _ContactFormViewState extends State<_ContactFormView> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    final existing = context.read<ContactFormCubit>().state.initialContact;
    _firstNameController =
        TextEditingController(text: existing?.firstName ?? '');
    _lastNameController = TextEditingController(text: existing?.lastName ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _cityController = TextEditingController(text: existing?.city ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    context.read<ContactFormCubit>().validateFields(
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
        );
  }

  Future<void> _onSave() async {
    await context.read<ContactFormCubit>().submit(
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          city: _cityController.text,
        );
  }

  void _onCancel() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContactFormCubit, ContactFormState>(
        listenWhen: (previous, current) => current is ContactFormSuccess,
        listener: (context, state) {
          if (state is ContactFormSuccess) {
            final saved = state.savedContact;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  widget.isEditMode
                      ? 'UPDATED: ${saved.fullName.toUpperCase()} (PENDING SYNC)'
                      : 'CREATED: ${saved.fullName.toUpperCase()} (PENDING SYNC)',
                ),
              ),
            );

            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/contact/${saved.id}');
            }
          }
        },
        builder: (context, formState) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.isEditMode ? 'CONTACT // EDIT' : 'CONTACT // NEW',
              ),
            ),
            body: switch (formState) {
              ContactFormInitial() =>
                const BlockLoadingView(message: 'LOADING CONTACT...'),
              ContactFormNotFound(:final contactId) => BlockEmptyView(
                  tag: 'NOT FOUND',
                  title: 'Contact Not Found',
                  subtitle:
                      'Cannot edit record #$contactId because it no longer exists.',
                  actionLabel: 'BACK TO CONTACTS',
                  onAction: () => context.go('/'),
                ),
              ContactFormReady() ||
              ContactFormSuccess() ||
              ContactFormFailure() =>
                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.zero,
                          ),
                          child: Text(
                            widget.isEditMode
                                ? 'MODE: EDIT // SAVES LOCALLY AS PENDING SYNC'
                                : 'MODE: CREATE // SAVES LOCALLY AS PENDING SYNC',
                            style: AppTextStyles.monoCaption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        if (formState is ContactFormFailure) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              border: Border.all(
                                color: AppColors.failed,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.zero,
                            ),
                            child: Text(
                              formState.errorMessage,
                              style: AppTextStyles.bodySecondary.copyWith(
                                color: AppColors.failed,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        BlockTextField(
                          controller: _firstNameController,
                          label: 'FIRST NAME *',
                          hintText: 'e.g. Ada',
                          enabled: !formState.isSaving,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[
                            AutofillHints.givenName
                          ],
                          errorText: formState.validation.firstNameError,
                          onChanged: (_) => _onFieldChanged(),
                        ),
                        const SizedBox(height: 14),
                        BlockTextField(
                          controller: _lastNameController,
                          label: 'LAST NAME *',
                          hintText: 'e.g. Lovelace',
                          enabled: !formState.isSaving,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[
                            AutofillHints.familyName
                          ],
                          errorText: formState.validation.lastNameError,
                          onChanged: (_) => _onFieldChanged(),
                        ),
                        const SizedBox(height: 14),
                        BlockTextField(
                          controller: _emailController,
                          label: 'EMAIL *',
                          hintText: 'ada@example.com',
                          enabled: !formState.isSaving,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.email],
                          errorText: formState.validation.emailError,
                          onChanged: (_) => _onFieldChanged(),
                        ),
                        const SizedBox(height: 14),
                        BlockTextField(
                          controller: _phoneController,
                          label: 'PHONE *',
                          hintText: '+1 415-555-0199',
                          enabled: !formState.isSaving,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[
                            AutofillHints.telephoneNumber,
                          ],
                          style: AppTextStyles.monoBody,
                          errorText: formState.validation.phoneError,
                          onChanged: (_) => _onFieldChanged(),
                        ),
                        const SizedBox(height: 14),
                        BlockTextField(
                          controller: _cityController,
                          label: 'CITY',
                          hintText: 'Optional (e.g. London)',
                          enabled: !formState.isSaving,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          autofillHints: const <String>[
                            AutofillHints.addressCity,
                          ],
                          onFieldSubmitted: (_) => _onSave(),
                        ),
                        const SizedBox(height: 24),
                        BlockButton(
                          label: widget.isEditMode
                              ? 'SAVE CHANGES'
                              : 'CREATE CONTACT',
                          variant: BlockButtonVariant.primary,
                          isLoading: formState.isSaving,
                          onPressed: formState.isSaving ? null : _onSave,
                        ),
                        const SizedBox(height: 12),
                        BlockButton(
                          label: 'CANCEL',
                          variant: BlockButtonVariant.secondary,
                          onPressed: formState.isSaving ? null : _onCancel,
                        ),
                      ],
                    ),
                  ),
                ),
            },
          );
        });
  }
}
