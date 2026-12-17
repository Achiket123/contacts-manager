part of 'contact_detail_cubit.dart';

/// Base state for [ContactDetailCubit].
///
/// State flow:
/// - [ContactDetailInitial] -> [ContactDetailLoading] -> [ContactDetailLoaded] | [ContactDetailNotFound] | [ContactDetailError]
/// - [ContactDetailLoaded] -> `deleteContact()` -> [ContactDetailDeleted] (optimistic removal)
sealed class ContactDetailState extends Equatable {
  const ContactDetailState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before [ContactDetailCubit.loadContact] runs.
final class ContactDetailInitial extends ContactDetailState {
  const ContactDetailInitial();
}

/// Loading state while looking up the contact record.
final class ContactDetailLoading extends ContactDetailState {
  const ContactDetailLoading();
}

/// Loaded state holding the resolved [contact].
final class ContactDetailLoaded extends ContactDetailState {
  const ContactDetailLoaded(
    this.contact, {
    this.isDeleting = false,
  });

  final Contact contact;
  final bool isDeleting;

  @override
  List<Object?> get props => <Object?>[contact, isDeleting];
}

/// State emitted when no contact matches [contactId].
final class ContactDetailNotFound extends ContactDetailState {
  const ContactDetailNotFound(this.contactId);

  final String contactId;

  @override
  List<Object?> get props => <Object?>[contactId];
}

/// Optimistic removal state emitted immediately when a contact is deleted.
final class ContactDetailDeleted extends ContactDetailState {
  const ContactDetailDeleted(this.deletedContact);

  final Contact deletedContact;

  @override
  List<Object?> get props => <Object?>[deletedContact];
}

/// Error state when loading or deleting a contact fails.
final class ContactDetailError extends ContactDetailState {
  const ContactDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
