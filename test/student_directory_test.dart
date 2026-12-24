import 'package:cic_hub/services/student_directory.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// The id -> uid index the app relies on. Its shape has to match what the
/// migration script writes, because both write the same documents.
void main() {
  group('StudentDirectory.indexDocument', () {
    test('holds the uid, the name and a server timestamp', () {
      final Map<String, dynamic> document = StudentDirectory.indexDocument(
        uid: 'uid-1',
        name: 'Ali Hassan',
      );

      expect(document.keys.toSet(), <String>{'uid', 'name', 'updatedAt'});
      expect(document['uid'], 'uid-1');
      expect(document['name'], 'Ali Hassan');
      expect(document['updatedAt'], isA<FieldValue>());
    });

    test('matches the field names the migration script writes', () {
      // tool/migrate_to_firebase_auth.js writes { uid, name, updatedAt }.
      final Map<String, dynamic> document = StudentDirectory.indexDocument(
        uid: 'uid-2',
        name: 'Mona',
      );

      expect(document.containsKey('uid'), isTrue);
      expect(document.containsKey('name'), isTrue);
      expect(document.containsKey('updatedAt'), isTrue);
    });
  });
}
