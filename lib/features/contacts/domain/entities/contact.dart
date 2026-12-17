/// Sync state for an offline-first contact row.
enum SyncStatus {
  synced,
  pending,
  failed,
}

/// Human-readable display helpers for [SyncStatus].
extension SyncStatusX on SyncStatus {
  String get label => switch (this) {
        SyncStatus.synced => 'SYNCED',
        SyncStatus.pending => 'PENDING',
        SyncStatus.failed => 'FAILED',
      };
}

/// Immutable domain entity representing a contact record.
class Contact {
  const Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.imageUrl,
    required this.city,
    this.syncStatus = SyncStatus.synced,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? imageUrl;
  final String city;
  final SyncStatus syncStatus;

  /// Combined display name.
  String get fullName {
    final combined = '$firstName $lastName'.trim();
    return combined.isEmpty ? 'Unnamed Contact' : combined;
  }

  /// Up to two uppercase initials computed safely for avatar blocks.
  String get initials {
    final first = firstName.trim();
    final last = lastName.trim();
    final buffer = StringBuffer();
    if (first.isNotEmpty) {
      buffer.write(first[0].toUpperCase());
    }
    if (last.isNotEmpty) {
      buffer.write(last[0].toUpperCase());
    }
    final result = buffer.toString();
    return result.isEmpty ? '?' : result;
  }

  static const Object _unset = Object();

  /// Returns a new [Contact] with the provided fields updated.
  Contact copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    Object? imageUrl = _unset,
    String? city,
    SyncStatus? syncStatus,
  }) {
    return Contact(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: identical(imageUrl, _unset) ? this.imageUrl : imageUrl as String?,
      city: city ?? this.city,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Contact &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.email == email &&
        other.phone == phone &&
        other.imageUrl == imageUrl &&
        other.city == city &&
        other.syncStatus == syncStatus;
  }

  @override
  int get hashCode => Object.hash(
        id,
        firstName,
        lastName,
        email,
        phone,
        imageUrl,
        city,
        syncStatus,
      );

  @override
  String toString() {
    return 'Contact(id: $id, fullName: $fullName, syncStatus: ${syncStatus.name})';
  }
}
