import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/presentation/providers/contacts_list_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Looks up a single contact by [id] for the detail and edit screens.
///
/// TODO(developer): Replace with a FutureProvider/StreamProvider backed by
/// `ContactsRepository.getContactById(id)` or a local DB row watch stream.
final contactDetailProvider = Provider.family<Contact?, String>((ref, id) {
  final listState = ref.watch(contactsListProvider);
  for (final contact in listState.contacts) {
    if (contact.id == id) {
      return contact;
    }
  }
  return ref.read(contactsListProvider.notifier).findById(id);
});
