import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';

/// Contract for offline-first contact storage and remote synchronization.
///
/// TODO(developer): Implement this interface in `features/contacts/data/`
/// backed by a local Drift SQLite database (source of truth) and a remote
/// Dio client targeting `https://dummyjson.com/users`, plus a pending-sync
/// queue with exponential backoff.
abstract interface class ContactsRepository {
  /// Watches contacts stored in the local database, optionally filtered by
  /// [query] (first name, last name, email, phone, or city).
  Stream<List<Contact>> watchContacts({String? query});

  /// Fetches a page of contacts from remote storage, persists them locally,
  /// and returns the resulting page.
  ///
  /// Uses [limit] and [skip] to match `dummyjson.com/users` pagination.
  Future<List<Contact>> fetchContactsPage({
    int limit = 20,
    int skip = 0,
    String? query,
  });

  /// Forces a refresh from the remote API and reconciles with local rows
  /// while preserving uncommitted local edits (`pending` / `failed`).
  Future<void> refreshContacts({String? query});

  /// Looks up a single contact by [id] from local storage.
  Future<Contact?> getContactById(String id);

  /// Creates a new contact locally with [SyncStatus.pending] and enqueues
  /// a remote create operation in the sync queue.
  Future<Contact> createContact(Contact contact);

  /// Updates an existing contact locally with [SyncStatus.pending] and
  /// enqueues a remote update operation in the sync queue.
  Future<Contact> updateContact(Contact contact);

  /// Deletes a contact locally (or marks tombstoned) and enqueues a remote
  /// delete operation in the sync queue.
  Future<void> deleteContact(String id);

  /// Attempts to flush all queued pending/failed operations to the remote API.
  Future<void> syncPendingChanges();

  /// Retries syncing a single contact row by [id].
  Future<void> retrySyncContact(String id);
}
