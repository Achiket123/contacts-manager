import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';

/// Remote API client for dummyjson.com/users.
///
/// Endpoints: GET /users with limit and skip, GET /users/search?q=,
/// POST /users/add, PUT /users/{id}, DELETE /users/{id}.
///
/// Remember: create, update, delete on dummyjson are simulated
/// and do not persist. The local store is the truth, say this
/// in the README.
///
/// TODO(student): implement with Dio, connect and receive timeouts,
/// typed failure on DioException instead of leaking it upward.
/// flutter pub add dio
abstract interface class ContactsRemoteDataSource {
  /// TODO(student): GET /users?limit=&skip=, or /users/search?q=
  /// when query is non-empty. Parse with ContactDto.
  Future<List<Contact>> fetchPage({
    int limit = 20,
    int skip = 0,
    String? query,
  });

  /// TODO(student): POST /users/add.
  Future<Contact> create(Contact contact);

  /// TODO(student): PUT /users/{id}.
  Future<Contact> update(Contact contact);

  /// TODO(student): DELETE /users/{id}.
  Future<void> delete(String id);
}

/// Typed failure so DioException never leaks past this layer.
/// TODO(student): throw this from your implementation, catch it
/// in the repository.
class ContactsRemoteFailure implements Exception {
  const ContactsRemoteFailure(this.message);
  final String message;

  @override
  String toString() => 'ContactsRemoteFailure: $message';
}
