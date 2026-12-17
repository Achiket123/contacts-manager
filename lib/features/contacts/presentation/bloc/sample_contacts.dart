import 'package:contacts_manager/features/contacts/domain/entities/contact.dart';

/// Hardcoded sample contacts used for Day 1 UI & pagination prototyping.
///
/// TODO(developer): Delete this file once `ContactsRepository` (Drift local DB
/// + dummyjson.com/users remote sync) is implemented in Day 2+.
const List<Contact> sampleContacts = <Contact>[
  Contact(
    id: '1',
    firstName: 'Emily',
    lastName: 'Johnson',
    email: 'emily.johnson@x.dummyjson.com',
    phone: '+81 965-431-3024',
    city: 'Phoenix',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '2',
    firstName: 'Michael',
    lastName: 'Williams',
    email: 'michael.williams@x.dummyjson.com',
    phone: '+49 258-627-6644',
    city: 'Houston',
    syncStatus: SyncStatus.pending,
  ),
  Contact(
    id: '3',
    firstName: 'Alexandrina-Elizabeth',
    lastName: 'Montgomery-Fitzwilliam',
    email: 'alexandrina.montgomery.fitzwilliam@enterprise-directory.example.com',
    phone: '+1 415-555-0198',
    city: 'San Francisco',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '4',
    firstName: 'James',
    lastName: 'Davis',
    email: 'james.davis@x.dummyjson.com',
    phone: '+49 614-958-9364',
    city: 'Seattle',
    syncStatus: SyncStatus.failed,
  ),
  Contact(
    id: '5',
    firstName: 'Emma',
    lastName: 'Miller',
    email: 'emma.miller@x.dummyjson.com',
    phone: '+91 759-776-1614',
    city: 'Jacksonville',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '6',
    firstName: 'Olivia',
    lastName: 'Wilson',
    email: 'olivia.wilson@x.dummyjson.com',
    phone: '+91 607-295-6448',
    city: 'Fort Worth',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '7',
    firstName: 'Alexander',
    lastName: 'Jones',
    email: 'alexander.jones@x.dummyjson.com',
    phone: '+61 260-824-4986',
    city: 'Indianapolis',
    syncStatus: SyncStatus.pending,
  ),
  Contact(
    id: '8',
    firstName: 'Ava',
    lastName: 'Taylor',
    email: 'ava.taylor@x.dummyjson.com',
    phone: '+1 458-853-7877',
    city: 'Fort Worth',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '9',
    firstName: 'Ethan',
    lastName: 'Martinez',
    email: 'ethan.martinez@x.dummyjson.com',
    phone: '+92 933-608-5081',
    city: 'San Antonio',
    syncStatus: SyncStatus.failed,
  ),
  Contact(
    id: '10',
    firstName: 'Isabella',
    lastName: 'Anderson',
    email: 'isabella.anderson@x.dummyjson.com',
    phone: '+49 770-658-4885',
    city: 'New York',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '11',
    firstName: 'Liam',
    lastName: 'Garcia',
    email: 'liam.garcia@x.dummyjson.com',
    phone: '+92 870-217-6201',
    city: 'Denver',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '12',
    firstName: 'Mia',
    lastName: 'Rodriguez',
    email: 'mia.rodriguez@x.dummyjson.com',
    phone: '+49 989-461-8403',
    city: 'Los Angeles',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '13',
    firstName: 'Noah',
    lastName: 'Hernandez',
    email: 'noah.hernandez@x.dummyjson.com',
    phone: '+49 393-605-6968',
    city: 'New York',
    syncStatus: SyncStatus.pending,
  ),
  Contact(
    id: '14',
    firstName: 'Charlotte',
    lastName: 'Lopez',
    email: 'charlotte.lopez@x.dummyjson.com',
    phone: '+44 373-953-5028',
    city: 'Columbus',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '15',
    firstName: 'William',
    lastName: 'Gonzalez',
    email: 'william.gonzalez@x.dummyjson.com',
    phone: '+81 905-252-7319',
    city: 'San Jose',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '16',
    firstName: 'Avery',
    lastName: 'Perez',
    email: 'avery.perez@x.dummyjson.com',
    phone: '+61 731-431-3457',
    city: 'Columbus',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '17',
    firstName: 'Evelyn',
    lastName: 'Sanchez',
    email: 'evelyn.sanchez@x.dummyjson.com',
    phone: '+1 611-391-8016',
    city: 'San Diego',
    syncStatus: SyncStatus.failed,
  ),
  Contact(
    id: '18',
    firstName: 'Logan',
    lastName: 'Torres',
    email: 'logan.torres@x.dummyjson.com',
    phone: '+81 507-434-8733',
    city: 'Columbus',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '19',
    firstName: 'Abigail',
    lastName: 'Rivera',
    email: 'abigail.rivera@x.dummyjson.com',
    phone: '+91 228-363-7806',
    city: 'Chicago',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '20',
    firstName: 'Jackson',
    lastName: 'Evans',
    email: 'jackson.evans@x.dummyjson.com',
    phone: '+44 468-628-6686',
    city: 'New York',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '21',
    firstName: 'Madison',
    lastName: 'Collins',
    email: 'madison.collins@x.dummyjson.com',
    phone: '+81 259-957-5711',
    city: 'Philadelphia',
    syncStatus: SyncStatus.pending,
  ),
  Contact(
    id: '22',
    firstName: 'Elijah',
    lastName: 'Stewart',
    email: 'elijah.stewart@x.dummyjson.com',
    phone: '+44 468-357-7872',
    city: 'Columbus',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '23',
    firstName: 'Chloe',
    lastName: 'Morales',
    email: 'chloe.morales@x.dummyjson.com',
    phone: '+92 468-541-7133',
    city: 'Dallas',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '24',
    firstName: 'Mateo',
    lastName: 'Nguyen',
    email: 'mateo.nguyen@x.dummyjson.com',
    phone: '+1 341-597-6694',
    city: 'San Jose',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '25',
    firstName: 'Harper',
    lastName: 'King',
    email: 'harper.king@x.dummyjson.com',
    phone: '+1 312-555-0144',
    city: 'Chicago',
    syncStatus: SyncStatus.synced,
  ),
  Contact(
    id: '26',
    firstName: 'Christopher-Bartholomew',
    lastName: 'Van Der Berg-Smythe',
    email: 'christopher.vanderbergsmythe@global-contacts.example.org',
    phone: '+44 20 7946 0921',
    city: 'Austin',
    syncStatus: SyncStatus.pending,
  ),
];

/// In-memory sample contacts store shared across Day 1 Blocs/Cubits.
///
/// TODO(developer): Replace with `ContactsRepository` (Drift local DB +
/// dummyjson.com/users remote sync) in Day 2+.
class SampleContactsStore {
  final List<Contact> _contacts = List<Contact>.from(sampleContacts);
  int _nextLocalId = 1000;

  /// Filters stored contacts by [query] against full name, email, phone, and city.
  List<Contact> filter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return List<Contact>.unmodifiable(_contacts);
    }
    return _contacts.where((c) {
      return c.fullName.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  /// Looks up a contact by [id] in the in-memory sample store.
  ///
  /// TODO(developer): Replace with `repository.getContactById(id)`.
  Contact? findById(String id) {
    for (final contact in _contacts) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  /// Creates or updates a contact and marks it [SyncStatus.pending].
  ///
  /// TODO(developer): Replace with `repository.createContact` /
  /// `repository.updateContact`.
  Contact saveContact({
    String? existingId,
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String city,
  }) {
    final trimmedFirst = firstName.trim();
    final trimmedLast = lastName.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    final trimmedCity = city.trim();

    late final Contact saved;
    if (existingId != null) {
      final index = _contacts.indexWhere((c) => c.id == existingId);
      final existing = index >= 0 ? _contacts[index] : null;
      saved = Contact(
        id: existingId,
        firstName: trimmedFirst,
        lastName: trimmedLast,
        email: trimmedEmail,
        phone: trimmedPhone,
        imageUrl: existing?.imageUrl,
        city: trimmedCity,
        syncStatus: SyncStatus.pending,
      );
      if (index >= 0) {
        _contacts[index] = saved;
      } else {
        _contacts.insert(0, saved);
      }
    } else {
      final newId = 'local-${_nextLocalId++}';
      saved = Contact(
        id: newId,
        firstName: trimmedFirst,
        lastName: trimmedLast,
        email: trimmedEmail,
        phone: trimmedPhone,
        city: trimmedCity,
        syncStatus: SyncStatus.pending,
      );
      _contacts.insert(0, saved);
    }

    return saved;
  }

  /// Removes a contact by [id] from the in-memory sample store and returns the
  /// removed contact (with its previous index) if present, to support rollback.
  ///
  /// TODO(developer): Replace with `repository.deleteContact(id)`.
  (Contact, int)? deleteContact(String id) {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index < 0) return null;
    final removed = _contacts.removeAt(index);
    return (removed, index);
  }

  /// Restores a previously deleted [contact] at [index] on optimistic rollback.
  void restoreContact(Contact contact, int index) {
    final clampedIndex = index.clamp(0, _contacts.length);
    _contacts.insert(clampedIndex, contact);
  }
}
