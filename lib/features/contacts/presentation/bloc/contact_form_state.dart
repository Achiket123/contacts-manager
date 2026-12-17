part of 'contact_form_cubit.dart';

/// Whether [ContactFormCubit] is creating a new contact or editing an existing one.
enum ContactFormMode {
  create,
  edit,
}

/// Per-field validation error messages managed by [ContactFormCubit].
class ContactFormValidationState extends Equatable {
  const ContactFormValidationState({
    this.firstNameError,
    this.lastNameError,
    this.emailError,
    this.phoneError,
  });

  final String? firstNameError;
  final String? lastNameError;
  final String? emailError;
  final String? phoneError;

  bool get isValid =>
      firstNameError == null &&
      lastNameError == null &&
      emailError == null &&
      phoneError == null;

  @override
  List<Object?> get props => <Object?>[
        firstNameError,
        lastNameError,
        emailError,
        phoneError,
      ];
}

/// Base state for [ContactFormCubit].
///
/// State flow:
/// - [ContactFormInitial] -> `initialize()` -> [ContactFormReady] | [ContactFormNotFound]
/// - [ContactFormReady] (`isSaving: false`) -> `submit()` -> validates fields
///   - invalid: [ContactFormReady] with `hasAttemptedSubmit: true` and populated [validation]
///   - valid: [ContactFormReady] (`isSaving: true`) -> [ContactFormSuccess] | [ContactFormFailure]
sealed class ContactFormState extends Equatable {
  const ContactFormState({
    this.mode = ContactFormMode.create,
    this.existingContactId,
    this.initialContact,
    this.validation = const ContactFormValidationState(),
    this.hasAttemptedSubmit = false,
    this.isSaving = false,
  });

  final ContactFormMode mode;
  final String? existingContactId;
  final Contact? initialContact;
  final ContactFormValidationState validation;
  final bool hasAttemptedSubmit;
  final bool isSaving;

  @override
  List<Object?> get props => <Object?>[
        mode,
        existingContactId,
        initialContact,
        validation,
        hasAttemptedSubmit,
        isSaving,
      ];
}

/// Initial state before [ContactFormCubit.initialize] runs.
final class ContactFormInitial extends ContactFormState {
  const ContactFormInitial();
}

/// Emitted in edit mode when the requested [contactId] no longer exists.
final class ContactFormNotFound extends ContactFormState {
  const ContactFormNotFound({required this.contactId})
      : super(
          mode: ContactFormMode.edit,
          existingContactId: contactId,
        );

  final String contactId;

  @override
  List<Object?> get props => <Object?>[contactId, ...super.props];
}

/// Active editing (and in-flight saving) state for create/edit form modes.
final class ContactFormReady extends ContactFormState {
  const ContactFormReady({
    required super.mode,
    super.existingContactId,
    super.initialContact,
    super.validation,
    super.hasAttemptedSubmit,
    super.isSaving,
  });
}

/// Terminal success state carrying the persisted [savedContact].
final class ContactFormSuccess extends ContactFormState {
  const ContactFormSuccess({
    required this.savedContact,
    required super.mode,
    super.existingContactId,
    super.initialContact,
    super.validation,
    super.hasAttemptedSubmit,
  }) : super(isSaving: false);

  final Contact savedContact;

  @override
  List<Object?> get props => <Object?>[savedContact, ...super.props];
}

/// Recoverable failure state carrying [errorMessage] while keeping form values intact.
final class ContactFormFailure extends ContactFormState {
  const ContactFormFailure({
    required this.errorMessage,
    required super.mode,
    super.existingContactId,
    super.initialContact,
    super.validation,
    super.hasAttemptedSubmit,
  }) : super(isSaving: false);

  final String errorMessage;

  @override
  List<Object?> get props => <Object?>[errorMessage, ...super.props];
}
