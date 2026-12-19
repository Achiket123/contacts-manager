import 'package:flutter_test/flutter_test.dart';

/// Repository unit tests, mandatory in the brief.
///
/// TODO(student): fake local and remote with mocktail.
/// flutter pub add --dev mocktail
void main() {
  group('ContactsRepositoryImpl', () {
    test('offline create queues an op and marks pending', () {
      // TODO(student)
    });

    test('flush success clears the queue and marks synced', () {
      // TODO(student)
    });

    test('flush failure keeps the op and schedules backoff', () {
      // TODO(student)
    });

    test('refresh does not overwrite a pending row', () {
      // TODO(student)
    });

    test('edit then delete leaves only the delete op', () {
      // TODO(student)
    });
  });
}
