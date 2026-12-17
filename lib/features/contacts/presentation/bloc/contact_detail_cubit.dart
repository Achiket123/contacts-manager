import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/contacts_list_bloc.dart';
import 'package:contacts_manager/features/contacts/presentation/bloc/sample_contacts.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'contact_detail_state.dart';

/// Manages single-contact lookup and optimistic deletion for the detail screen.
///
/// State flow:
/// 1. [loadContact] -> [ContactDetailLoading] -> [ContactDetailLoaded] | [ContactDetailNotFound] | [ContactDetailError]
/// 2. [deleteContact] -> optimistically removes the record from [SampleContactsStore],
///    syncs [ContactsListBloc], and emits [ContactDetailDeleted] (rolling back on failure).
///
/// TODO(developer): Replace [SampleContactsStore] with
/// `ContactsRepository.getContactById(id)` and `ContactsRepository.deleteContact(id)`.
class ContactDetailCubit extends Cubit<ContactDetailState> {
  ContactDetailCubit({
    required SampleContactsStore store,
    required ContactsListBloc contactsListBloc,
  })  : _store = store,
        _contactsListBloc = contactsListBloc,
        super(const ContactDetailInitial());

  final SampleContactsStore _store;
  final ContactsListBloc _contactsListBloc;

  /// Loads a single contact by [id].
  void loadContact(String id) {
    emit(const ContactDetailLoading());
    try {
      // TODO(developer): Replace with `repository.getContactById(id)` / watch stream.
      final contact = _store.findById(id);
      if (contact == null) {
        emit(ContactDetailNotFound(id));
        return;
      }
      emit(ContactDetailLoaded(contact));
    } catch (error) {
      emit(ContactDetailError('Failed to load contact: $error'));
    }
  }

  /// Optimistically deletes the currently loaded contact and notifies [ContactsListBloc].
  Future<void> deleteContact() async {
    final current = state;
    if (current is! ContactDetailLoaded || current.isDeleting) {
      return;
    }

    final target = current.contact;
    final removedRecord = _store.deleteContact(target.id);
    _contactsListBloc.add(const ContactsListDataSynced());

    // Emit optimistic removal state immediately for responsive offline-first UX.
    emit(ContactDetailDeleted(target));

    try {
      // TODO(developer): Enqueue remote delete via `repository.deleteContact(target.id)`.
      await Future<void>.value();
    } catch (error) {
      if (removedRecord != null) {
        _store.restoreContact(removedRecord.$1, removedRecord.$2);
        _contactsListBloc.add(const ContactsListDataSynced());
      }
      if (!isClosed) {
        emit(ContactDetailError('Failed to delete contact: $error'));
        emit(ContactDetailLoaded(target));
      }
    }
  }
}
