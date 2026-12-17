import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'contact_form_state.dart';

/// Handles create/edit form initialization, field validation state,
/// double-tap submission guard, and save success/failure states.
///
/// State flow:
/// 1. [initialize] -> [ContactFormReady] (create or edit mode) or [ContactFormNotFound]
/// 2. [validateFields] -> updates [ContactFormValidationState] live after first submit attempt
/// 3. [submit] -> guards against concurrent saves (`isSaving`), validates all fields,
///    persists locally with [SyncStatus.pending], syncs [ContactsListBloc], and emits
///    [ContactFormSuccess] or [ContactFormFailure].
///
/// TODO(developer): Replace [SampleContactsStore] persistence with
/// `ContactsRepository.createContact` / `ContactsRepository.updateContact`.
class ContactFormCubit extends Cubit<ContactFormState> {
  ContactFormCubit({
    required SampleContactsStore store,
    required ContactsListBloc contactsListBloc,
  })  : _store = store,
        _contactsListBloc = contactsListBloc,
        super(const ContactFormInitial());

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phoneAllowedChars = RegExp(r'^[+\d\s\-()]+$');

  final SampleContactsStore _store;
  final ContactsListBloc _contactsListBloc;

  /// Initializes the form in create mode (`contactId == null`) or edit mode.
  void initialize({String? contactId}) {
    if (contactId == null) {
      emit(const ContactFormReady(mode: ContactFormMode.create));
      return;
    }

    final existing = _store.findById(contactId);
    if (existing == null) {
      emit(ContactFormNotFound(contactId: contactId));
      return;
    }

    emit(
      ContactFormReady(
        mode: ContactFormMode.edit,
        existingContactId: contactId,
        initialContact: existing,
      ),
    );
  }

  /// Re-validates field values on user edit once a submission has been attempted.
  void validateFields({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) {
    if (!state.hasAttemptedSubmit || state.isSaving) {
      return;
    }
    if (state is ContactFormInitial || state is ContactFormNotFound) {
      return;
    }

    final validation = _validateAll(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );

    emit(
      ContactFormReady(
        mode: state.mode,
        existingContactId: state.existingContactId,
        initialContact: state.initialContact,
        validation: validation,
        hasAttemptedSubmit: true,
        isSaving: false,
      ),
    );
  }

  /// Validates and persists the contact with a double-tap submission guard.
  Future<void> submit({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String city,
  }) async {
    if (state.isSaving ||
        state is ContactFormInitial ||
        state is ContactFormNotFound) {
      return;
    }

    final validation = _validateAll(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );

    if (!validation.isValid) {
      emit(
        ContactFormReady(
          mode: state.mode,
          existingContactId: state.existingContactId,
          initialContact: state.initialContact,
          validation: validation,
          hasAttemptedSubmit: true,
          isSaving: false,
        ),
      );
      return;
    }

    emit(
      ContactFormReady(
        mode: state.mode,
        existingContactId: state.existingContactId,
        initialContact: state.initialContact,
        validation: const ContactFormValidationState(),
        hasAttemptedSubmit: true,
        isSaving: true,
      ),
    );

    try {
      // TODO(developer): Replace simulated delay with repository call.
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final saved = _store.saveContact(
        existingId: state.existingContactId,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        city: city,
      );

      _contactsListBloc.add(const ContactsListDataSynced());

      if (isClosed) return;
      emit(
        ContactFormSuccess(
          savedContact: saved,
          mode: state.mode,
          existingContactId: state.existingContactId,
          initialContact: state.initialContact,
          validation: const ContactFormValidationState(),
          hasAttemptedSubmit: true,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        ContactFormFailure(
          errorMessage: 'Failed to save contact: $error',
          mode: state.mode,
          existingContactId: state.existingContactId,
          initialContact: state.initialContact,
          validation: const ContactFormValidationState(),
          hasAttemptedSubmit: true,
        ),
      );
    }
  }

  ContactFormValidationState _validateAll({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) {
    return ContactFormValidationState(
      firstNameError: _validateRequiredName(firstName, 'First name'),
      lastNameError: _validateRequiredName(lastName, 'Last name'),
      emailError: _validateEmail(email),
      phoneError: _validatePhone(phone),
    );
  }

  String? _validateRequiredName(String value, String fieldLabel) {
    if (value.trim().isEmpty) {
      return '$fieldLabel is required';
    }
    return null;
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String value) {
    final trimmed = value.trim();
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
}
