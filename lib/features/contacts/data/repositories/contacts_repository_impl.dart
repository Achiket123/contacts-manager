import 'package:contacts_manager/features/contacts/data/datasources/contacts_local_data_source.dart';
import 'package:contacts_manager/features/contacts/data/datasources/contacts_remote_data_source.dart';
import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';
import 'package:contacts_manager/features/contacts/domain/repositories/contacts_repository.dart';

/// Repository implementation. Local DB is the source of truth,
/// remote is only a sync target.
///
/// TODO(student): implement every method. Rules from the plan:
/// - fetchContactsPage: remote page, upsert into local, return
///   local rows. On network failure, return what local has.
/// - refreshContacts: page one again, never overwrite rows whose
///   sync_status is pending or failed.
/// - create, update, delete: write local first with pending
///   status, enqueue the operation, then try to flush if online.
///   Delete is optimistic, row gone from UI immediately.
/// - syncPendingChanges: walk the queue in order, one op at a
///   time. Success removes the op and marks the row synced.
///   Failure bumps attempts, next_retry_at with exponential
///   backoff 2, 4, 8, 16, 32 seconds capped, row marked failed
///   after your chosen max attempts.
/// - Conflict rule: edit then delete offline, delete wins, earlier
///   queued create or update ops for that id are dropped. Create
///   then delete before first sync: both ops cancel, nothing sent.
class ContactsRepositoryImpl implements ContactsRepository {
  ContactsRepositoryImpl({
    required ContactsLocalDataSource local,
    required ContactsRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  // ignore: unused_field
  final ContactsLocalDataSource _local;
  // ignore: unused_field
  final ContactsRemoteDataSource _remote;

  @override
  Stream<List<Contact>> watchContacts({String? query}) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<List<Contact>> fetchContactsPage({
    int limit = 20,
    int skip = 0,
    String? query,
  }) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<void> refreshContacts({String? query}) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<Contact?> getContactById(String id) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<Contact> createContact(Contact contact) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<Contact> updateContact(Contact contact) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<void> deleteContact(String id) {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<void> syncPendingChanges() {
    throw UnimplementedError('TODO(student)');
  }

  @override
  Future<void> retrySyncContact(String id) {
    throw UnimplementedError('TODO(student)');
  }
}
