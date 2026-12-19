import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';

/// Local database, the single source of truth for the UI.
///
/// Decision to be able to explain: UI reads only this DB, never
/// the network. That is the offline-first claim in one sentence.
///
/// TODO(student): implement with sqflite. Add dependencies first:
/// flutter pub add sqflite path path_provider
abstract interface class ContactsLocalDataSource {
  /// Table definitions. TODO(student): run these in onCreate.
  static const String createContactsTable = '''
    CREATE TABLE contacts (
      id TEXT PRIMARY KEY,
      first_name TEXT NOT NULL,
      last_name TEXT NOT NULL,
      email TEXT NOT NULL,
      phone TEXT NOT NULL,
      image_url TEXT,
      city TEXT NOT NULL,
      sync_status TEXT NOT NULL,
      updated_at INTEGER NOT NULL
    )
  ''';

  static const String createSyncQueueTable = '''
    CREATE TABLE sync_queue (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      contact_id TEXT NOT NULL,
      operation TEXT NOT NULL,
      payload TEXT NOT NULL,
      attempts INTEGER NOT NULL DEFAULT 0,
      next_retry_at INTEGER,
      created_at INTEGER NOT NULL
    )
  ''';

  /// TODO(student): batch insert-or-replace, one transaction.
  Future<void> upsertContacts(List<Contact> contacts);

  /// TODO(student): query with optional search filter across
  /// first_name, last_name, email, phone, city. Order by name.
  Future<List<Contact>> queryContacts({String? search});

  /// TODO(student): single row by id, null if absent.
  Future<Contact?> getById(String id);

  /// TODO(student): insert-or-replace one contact.
  Future<void> insertOrReplace(Contact contact);

  /// TODO(student): delete one row by id.
  Future<void> deleteById(String id);

  /// TODO(student): add an operation to sync_queue.
  Future<void> enqueue(SyncQueueEntry entry);

  /// TODO(student): queued ops in created order, only those whose
  /// next_retry_at is null or already passed.
  Future<List<SyncQueueEntry>> pendingOps();

  /// TODO(student): remove a completed op.
  Future<void> removeOp(int opId);

  /// TODO(student): bump attempts, set next_retry_at with backoff.
  Future<void> markOpFailed(int opId, {required DateTime nextRetryAt});
}

/// Kind of queued remote operation.
enum SyncOperation { create, update, delete }

/// One row of the sync_queue table. Constructor only, logic is yours.
class SyncQueueEntry {
  const SyncQueueEntry({
    this.id,
    required this.contactId,
    required this.operation,
    required this.payloadJson,
    this.attempts = 0,
    this.nextRetryAt,
    required this.createdAt,
  });

  final int? id;
  final String contactId;
  final SyncOperation operation;
  final String payloadJson;
  final int attempts;
  final DateTime? nextRetryAt;
  final DateTime createdAt;
}
