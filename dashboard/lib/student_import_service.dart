import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'account_service.dart';
import 'student_import.dart';

/// One row that was imported (or attempted and failed).
class ImportedStudent {
  ImportedStudent({
    required this.row,
    this.uid,
    this.password,
    this.error,
    this.profileWritten = false,
    this.indexWritten = false,
  });

  final StudentImportRow row;
  final String? uid;

  /// The password handed to the account, when this run generated it.
  final String? password;

  /// Why it failed. Null when the student was created.
  final String? error;

  /// `students/{id}` written.
  final bool profileWritten;

  /// `studentUids/{id}` written.
  final bool indexWritten;

  bool get succeeded => error == null && profileWritten && indexWritten;
}

class ImportOutcome {
  ImportOutcome(this.results);

  final List<ImportedStudent> results;

  int get createdCount =>
      results.where((ImportedStudent r) => r.succeeded).length;

  int get failedCount =>
      results.where((ImportedStudent r) => !r.succeeded).length;
}

/// Writes the accounts and documents for a previewed import.
///
/// One row produces three writes, in this order:
///
///   1. a Firebase Auth account and `users/{uid}` (via [AccountService])
///   2. `students/{id}` - the profile the app reads
///   3. `studentUids/{id}` - the id -> uid index the app uses to attach
///      documents to the right account
///
/// Rows run one at a time so a failure is attributable to a row and the
/// progress bar means something. Nothing is written until the admin confirms.
class StudentImportService {
  StudentImportService({
    FirebaseFirestore? firestore,
    AccountService? accounts,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _accounts = accounts ?? AccountService();

  final FirebaseFirestore _firestore;
  final AccountService _accounts;

  /// Reads what Firestore already holds, so the preview can flag collisions
  /// before anything is written.
  Future<({Set<String> ids, Set<String> emails})> existingStudents() async {
    final QuerySnapshot<Map<String, dynamic>> students =
        await _firestore.collection('students').get();
    final Set<String> ids = <String>{};
    final Set<String> emails = <String>{};
    for (final DocumentSnapshot<Map<String, dynamic>> doc in students.docs) {
      ids.add(doc.id);
      final Map<String, dynamic> data = doc.data() ?? const {};
      final String id = (data['id'] ?? '').toString().trim();
      if (id.isNotEmpty) ids.add(id);
      final String email = (data['email'] ?? '').toString().trim().toLowerCase();
      if (email.isNotEmpty) emails.add(email);
    }
    return (ids: ids, emails: emails);
  }

  Future<ImportOutcome> import({
    required List<StudentImportRow> rows,
    required String Function(StudentImportRow row) passwordFor,
    void Function(int done, int total)? onProgress,
    bool Function()? shouldStop,
  }) async {
    final List<ImportedStudent> results = <ImportedStudent>[];

    for (int i = 0; i < rows.length; i++) {
      if (shouldStop != null && shouldStop()) break;
      final StudentImportRow row = rows[i];
      results.add(await _importOne(row, passwordFor(row)));
      onProgress?.call(i + 1, rows.length);
    }

    return ImportOutcome(results);
  }

  Future<ImportedStudent> _importOne(
    StudentImportRow row,
    String password,
  ) async {
    ProvisionedAccount account;
    try {
      account = await _accounts.createAccount(
        role: 'student',
        profileId: row.id,
        name: row.name,
        email: row.email,
        password: password,
      );
    } catch (e) {
      return ImportedStudent(
        row: row,
        error: _readableAuthError(e),
      );
    }

    bool profileWritten = false;
    bool indexWritten = false;
    String? error;

    try {
      await _firestore.collection('students').doc(row.id).set({
        ...row.studentProfile(),
        'createdAt': FieldValue.serverTimestamp(),
        'importedAt': FieldValue.serverTimestamp(),
        'importedBy': _currentUid,
      });
      profileWritten = true;
    } catch (e) {
      error = 'Account created (uid ${account.uid}) but the student profile '
          'could not be written: $e';
    }

    if (profileWritten) {
      try {
        await _firestore.collection('studentUids').doc(row.id).set({
          'uid': account.uid,
          'name': row.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        indexWritten = true;
      } catch (e) {
        error = 'Student created but the id -> uid index could not be written, '
            'so their own records will not link: $e';
      }
    }

    return ImportedStudent(
      row: row,
      uid: account.uid,
      password: password,
      error: error,
      profileWritten: profileWritten,
      indexWritten: indexWritten,
    );
  }

  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;

  /// Firebase's error text is long and starts with an exception name; the codes
  /// the admin will actually hit get a plain sentence.
  String _readableAuthError(Object error) {
    final String text = error.toString();
    if (text.contains('email-already-in-use')) {
      return 'That email already has a sign-in account';
    }
    if (text.contains('invalid-email')) {
      return 'Firebase rejected the email address';
    }
    if (text.contains('weak-password')) {
      return 'Password is too weak (at least 6 characters)';
    }
    if (text.contains('operation-not-allowed')) {
      return 'Email/password sign-in is disabled in Firebase Authentication';
    }
    if (text.contains('network-request-failed')) {
      return 'Network error';
    }
    return text;
  }
}

/// A CSV of the credentials this run created, so the admin can hand them out.
String buildCredentialCsv(List<ImportedStudent> results) {
  final StringBuffer buffer = StringBuffer('studentId,name,email,password\n');
  for (final ImportedStudent result in results) {
    if (!result.succeeded) continue;
    buffer
      ..write(_csvCell(result.row.id))
      ..write(',')
      ..write(_csvCell(result.row.name))
      ..write(',')
      ..write(_csvCell(result.row.email))
      ..write(',')
      ..write(_csvCell(result.password ?? ''))
      ..write('\n');
  }
  return buffer.toString();
}

String _csvCell(String value) {
  final String cleaned = value.replaceAll('\r', ' ').replaceAll('\n', ' ');
  if (cleaned.contains(',') || cleaned.contains('"')) {
    return '"${cleaned.replaceAll('"', '""')}"';
  }
  return cleaned;
}
