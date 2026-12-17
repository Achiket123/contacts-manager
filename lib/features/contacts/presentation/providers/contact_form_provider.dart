import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contacts_list_provider.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Submission state for the create/edit contact form.
class ContactFormState extends Equatable {
  const ContactFormState({
    this.isSubmitting = false,
    this.errorMessage,
  });

  final bool isSubmitting;
  final String? errorMessage;

  ContactFormState copyWith({
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ContactFormState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[isSubmitting, errorMessage];
}

/// Handles contact creation and updates with a double-tap submission guard.
///
/// TODO(developer): Replace sample-store persistence with `ContactsRepository`.
class ContactFormNotifier extends AutoDisposeNotifier<ContactFormState> {
  @override
  ContactFormState build() {
    return const ContactFormState();
  }

  /// Persists the contact form and returns the saved [Contact], or `null` if a
  /// submission is already in flight (double-tap guard) or failed.
  Future<Contact?> submit({
    String? existingId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String city,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      // TODO(developer): Replace simulated delay with repository call.
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final saved = ref.read(contactsListProvider.notifier).saveContact(
            existingId: existingId,
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            city: city,
          );

      state = state.copyWith(isSubmitting: false);
      return saved;
    } catch (error) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Failed to save contact: $error',
      );
      return null;
    }
  }
}

final contactFormProvider =
    NotifierProvider.autoDispose<ContactFormNotifier, ContactFormState>(
  ContactFormNotifier.new,
);
