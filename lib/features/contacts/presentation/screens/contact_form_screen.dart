import 'package:contacts_manager/core/theme/app_colors.dart';
import 'package:contacts_manager/core/theme/app_text_styles.dart';
import 'package:contacts_manager/core/widgets/block_button.dart';
import 'package:contacts_manager/core/widgets/block_text_field.dart';
import 'package:contacts_manager/core/widgets/state_views.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contact_detail_provider.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contact_form_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Create and Edit screen for a contact record with inline validation and
/// double-tap submission protection.
class ContactFormScreen extends ConsumerStatefulWidget {
  const ContactFormScreen({
    super.key,
    this.contactId,
  });

  final String? contactId;

  bool get isEditMode => contactId != null;

  @override
  ConsumerState<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends ConsumerState<ContactFormScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneAllowedChars = RegExp(r'^[+\d\s\-()]+$');

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _contactMissing = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.isEditMode
        ? ref.read(contactDetailProvider(widget.contactId!))
        : null;

    _contactMissing = widget.isEditMode && existing == null;
    _firstNameController =
        TextEditingController(text: existing?.firstName ?? '');
    _lastNameController =
        TextEditingController(text: existing?.lastName ?? '');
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

  String? _validateRequiredName(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number is required';
    }
    if (!_phoneAllowedChars.hasMatch(trimmed)) {
      return 'Phone contains invalid characters';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 7) {
      return 'Enter at least 7 digits';
    }
    return null;
  }

  Future<void> _onSave() async {
    if (ref.read(contactFormProvider).isSubmitting) {
      return;
    }

    if (_autovalidateMode == AutovalidateMode.disabled) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final saved = await ref.read(contactFormProvider.notifier).submit(
          existingId: widget.contactId,
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          city: _cityController.text,
        );

    if (saved == null || !mounted) {
      return;
    }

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

  void _onCancel() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(contactFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditMode ? 'CONTACT // EDIT' : 'CONTACT // NEW',
        ),
      ),
      body: _contactMissing
          ? BlockEmptyView(
              tag: 'NOT FOUND',
              title: 'Contact Not Found',
              subtitle:
                  'Cannot edit record #${widget.contactId} because it no longer exists.',
              actionLabel: 'BACK TO CONTACTS',
              onAction: () => context.go('/'),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidateMode,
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
                      if (formState.errorMessage != null) ...[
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
                            formState.errorMessage!,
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
                        enabled: !formState.isSubmitting,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.givenName],
                        validator: (value) =>
                            _validateRequiredName(value, 'First name'),
                      ),
                      const SizedBox(height: 14),
                      BlockTextField(
                        controller: _lastNameController,
                        label: 'LAST NAME *',
                        hintText: 'e.g. Lovelace',
                        enabled: !formState.isSubmitting,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.familyName],
                        validator: (value) =>
                            _validateRequiredName(value, 'Last name'),
                      ),
                      const SizedBox(height: 14),
                      BlockTextField(
                        controller: _emailController,
                        label: 'EMAIL *',
                        hintText: 'ada@example.com',
                        enabled: !formState.isSubmitting,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[AutofillHints.email],
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      BlockTextField(
                        controller: _phoneController,
                        label: 'PHONE *',
                        hintText: '+1 415-555-0199',
                        enabled: !formState.isSubmitting,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const <String>[
                          AutofillHints.telephoneNumber,
                        ],
                        style: AppTextStyles.monoBody,
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 14),
                      BlockTextField(
                        controller: _cityController,
                        label: 'CITY',
                        hintText: 'Optional (e.g. London)',
                        enabled: !formState.isSubmitting,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        autofillHints: const <String>[
                          AutofillHints.addressCity,
                        ],
                        onFieldSubmitted: (_) => _onSave(),
                      ),
                      const SizedBox(height: 24),
                      BlockButton(
                        label:
                            widget.isEditMode ? 'SAVE CHANGES' : 'CREATE CONTACT',
                        variant: BlockButtonVariant.primary,
                        isLoading: formState.isSubmitting,
                        onPressed: formState.isSubmitting ? null : _onSave,
                      ),
                      const SizedBox(height: 12),
                      BlockButton(
                        label: 'CANCEL',
                        variant: BlockButtonVariant.secondary,
                        onPressed: formState.isSubmitting ? null : _onCancel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
