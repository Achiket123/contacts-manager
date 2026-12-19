import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';

/// Maps dummyjson user JSON to the domain [Contact].
///
/// API shape to handle: id is a number there, String in the entity,
/// city sits under address.city, image is the avatar field.
abstract final class ContactDto {
  /// TODO(student): parse one dummyjson user map into a Contact.
  /// Decide defaults for missing fields and be able to explain them.
  static Contact fromJson(Map<String, dynamic> json) {
    throw UnimplementedError('TODO(student): implement ContactDto.fromJson');
  }

  /// TODO(student): serialize a Contact for POST/PUT payloads and
  /// for the sync_queue payload column.
  static Map<String, dynamic> toJson(Contact contact) {
    throw UnimplementedError('TODO(student): implement ContactDto.toJson');
  }
}
