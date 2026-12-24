import 'dart:math';

/// Parsing and validation for the bulk student import.
///
/// Pure Dart on purpose: no Flutter, no Firestore. The dashboard page reads a
/// file, hands the rows to [StudentImportBuilder], shows the preview and only
/// then writes anything. Everything here is unit tested in
/// `test/student_import_test.dart`.

/// The fields a student row can carry, named the way the `students` documents
/// name them.
class StudentFields {
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String phone = 'phone';
  static const String address = 'address';
  static const String level = 'level';
  static const String credits = 'credits';
  static const String collegeName = 'collegeName';
  static const String major = 'major';
  static const String gpa = 'gpa';

  /// Columns the import refuses to run without. These are the fields the app's
  /// "Add Student" form also insists on; phone and address stay optional so a
  /// registration sheet without them still imports.
  static const List<String> required = [
    id,
    name,
    email,
    level,
    credits,
    collegeName,
    major,
    gpa,
  ];

  static const Map<String, String> labels = {
    id: 'Student ID',
    name: 'Name',
    email: 'Email',
    phone: 'Phone',
    address: 'Address',
    level: 'Level',
    credits: 'Credits',
    collegeName: 'College',
    major: 'Major',
    gpa: 'GPA',
  };
}

enum ImportRowStatus {
  /// Everything checks out; the row will be created.
  ready,

  /// A required value is missing or malformed.
  invalid,

  /// Another row in the same file already uses this id or email.
  duplicateInFile,

  /// A student with this id or email already exists in Firestore.
  duplicateInDatabase,
}

/// One line of the uploaded file, already mapped to [StudentFields] and
/// validated.
class StudentImportRow {
  StudentImportRow({required this.rowNumber, required this.values});

  /// Line number in the file, counting the header as line 1.
  final int rowNumber;

  /// Canonical field -> trimmed cell value.
  final Map<String, String> values;

  final List<String> errors = [];
  final List<String> duplicateReasons = [];
  ImportRowStatus status = ImportRowStatus.ready;

  bool get isReady => status == ImportRowStatus.ready;

  String get id => (values[StudentFields.id] ?? '').trim();

  String get email =>
      (values[StudentFields.email] ?? '').trim().toLowerCase();

  String get name => (values[StudentFields.name] ?? '').trim();

  int? get numericId => int.tryParse(id);

  /// A short human summary for the preview table.
  String get label {
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    return 'Row $rowNumber';
  }

  /// Why the row will not be imported, in one line.
  String get reason {
    if (errors.isNotEmpty) return errors.join(' · ');
    if (duplicateReasons.isNotEmpty) return duplicateReasons.join(' · ');
    return '';
  }

  /// The `students/{id}` document the app expects. `lastLogin` is left out: the
  /// student has never signed in, and the model treats a missing value as
  /// "never".
  Map<String, dynamic> studentProfile() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': (values[StudentFields.phone] ?? '').trim(),
      'address': (values[StudentFields.address] ?? '').trim(),
      'level': int.parse(values[StudentFields.level]!.trim()),
      'credits': int.parse(values[StudentFields.credits]!.trim()),
      'collegeName': (values[StudentFields.collegeName] ?? '').trim(),
      'major': (values[StudentFields.major] ?? '').trim(),
      'gpa': double.parse(values[StudentFields.gpa]!.trim()),
      'totalPoints': 0,
    };
  }
}

/// The result of reading a file: the rows plus whatever was wrong with the
/// file as a whole.
class StudentImportPreview {
  StudentImportPreview({
    required this.rows,
    required this.missingColumns,
    required this.mappedColumns,
  });

  final List<StudentImportRow> rows;

  /// Required fields the header did not provide.
  final List<String> missingColumns;

  /// Canonical fields the header did provide, in column order.
  final List<String> mappedColumns;

  bool get hasMissingColumns => missingColumns.isNotEmpty;

  int get total => rows.length;

  int get readyCount => rows.where((StudentImportRow r) => r.isReady).length;

  int get invalidCount =>
      rows.where((StudentImportRow r) => r.status == ImportRowStatus.invalid).length;

  int get duplicateCount => rows
      .where(
        (StudentImportRow r) =>
            r.status == ImportRowStatus.duplicateInFile ||
            r.status == ImportRowStatus.duplicateInDatabase,
      )
      .length;

  List<StudentImportRow> get readyRows =>
      rows.where((StudentImportRow r) => r.isReady).toList();
}

class StudentImportBuilder {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phonePattern = RegExp(r'^[+()\-\s0-9]{6,20}$');

  /// Header spellings people actually use, keyed by a normalised header
  /// (lower case, letters and digits only).
  static const Map<String, String> _aliases = {
    'id': StudentFields.id,
    'studentid': StudentFields.id,
    'studentnumber': StudentFields.id,
    'studentno': StudentFields.id,
    'number': StudentFields.id,
    'name': StudentFields.name,
    'fullname': StudentFields.name,
    'studentname': StudentFields.name,
    'email': StudentFields.email,
    'emailaddress': StudentFields.email,
    'mail': StudentFields.email,
    'phone': StudentFields.phone,
    'phonenumber': StudentFields.phone,
    'mobile': StudentFields.phone,
    'address': StudentFields.address,
    'level': StudentFields.level,
    'year': StudentFields.level,
    'credits': StudentFields.credits,
    'credit': StudentFields.credits,
    'credithours': StudentFields.credits,
    'college': StudentFields.collegeName,
    'collegename': StudentFields.collegeName,
    'faculty': StudentFields.collegeName,
    'major': StudentFields.major,
    'department': StudentFields.major,
    'program': StudentFields.major,
    'gpa': StudentFields.gpa,
    'gradeaverage': StudentFields.gpa,
  };

  /// The canonical field for a header cell, or null when the column is not one
  /// the import understands.
  static String? canonicalField(String rawHeader) {
    final String key = rawHeader.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );
    if (key.isEmpty) return null;
    return _aliases[key];
  }

  /// Builds a preview from a parsed table. The first row is the header.
  ///
  /// [existingIds] and [existingEmails] are what Firestore already holds, so a
  /// row that would collide is flagged instead of failing mid-import.
  static StudentImportPreview build({
    required List<List<String>> table,
    Set<String> existingIds = const {},
    Set<String> existingEmails = const {},
  }) {
    if (table.isEmpty) {
      return StudentImportPreview(
        rows: const [],
        missingColumns: List<String>.from(StudentFields.required),
        mappedColumns: const [],
      );
    }

    final List<String> header = table.first;
    final Map<String, int> columns = <String, int>{};
    for (int i = 0; i < header.length; i++) {
      final String? field = canonicalField(header[i]);
      if (field != null && !columns.containsKey(field)) {
        columns[field] = i;
      }
    }

    final List<String> missing = StudentFields.required
        .where((String field) => !columns.containsKey(field))
        .toList();

    final List<StudentImportRow> rows = [];
    final Set<String> seenIds = <String>{};
    final Set<String> seenEmails = <String>{};
    final Set<String> idsInDatabase = existingIds
        .map((String value) => value.trim())
        .toSet();
    final Set<String> emailsInDatabase = existingEmails
        .map((String value) => value.trim().toLowerCase())
        .toSet();

    for (int i = 1; i < table.length; i++) {
      final List<String> cells = table[i];
      final Map<String, String> values = <String, String>{};
      columns.forEach((String field, int index) {
        values[field] = index < cells.length ? cells[index].trim() : '';
      });

      final StudentImportRow row = StudentImportRow(
        rowNumber: i + 1,
        values: values,
      );
      row.errors.addAll(validateRow(values));
      if (row.errors.isNotEmpty) row.status = ImportRowStatus.invalid;

      final String id = row.id;
      final String email = row.email;

      if (row.status == ImportRowStatus.ready) {
        if (id.isNotEmpty && idsInDatabase.contains(id)) {
          row.duplicateReasons.add('Student ID $id already exists');
        }
        if (email.isNotEmpty && emailsInDatabase.contains(email)) {
          row.duplicateReasons.add('Email $email already has an account');
        }
        if (id.isNotEmpty && seenIds.contains(id)) {
          row.duplicateReasons.add('Student ID $id appears twice in the file');
        }
        if (email.isNotEmpty && seenEmails.contains(email)) {
          row.duplicateReasons.add('Email $email appears twice in the file');
        }
        if (row.duplicateReasons.isNotEmpty) {
          row.status = row.duplicateReasons.any(
                (String reason) => reason.contains('already exists') ||
                    reason.contains('already has an account'),
              )
              ? ImportRowStatus.duplicateInDatabase
              : ImportRowStatus.duplicateInFile;
        }
      }

      if (id.isNotEmpty) seenIds.add(id);
      if (email.isNotEmpty) seenEmails.add(email);
      rows.add(row);
    }

    return StudentImportPreview(
      rows: rows,
      missingColumns: missing,
      mappedColumns: columns.keys.toList(),
    );
  }

  /// The rules the app's "Add Student" form enforces, applied to one row.
  static List<String> validateRow(Map<String, String> values) {
    final List<String> errors = [];

    final String id = (values[StudentFields.id] ?? '').trim();
    if (id.isEmpty) {
      errors.add('Student ID is missing');
    } else if (int.tryParse(id) == null) {
      errors.add('Student ID must be a number');
    } else if (int.parse(id) <= 0) {
      errors.add('Student ID must be positive');
    }

    if ((values[StudentFields.name] ?? '').trim().isEmpty) {
      errors.add('Name is missing');
    }

    final String email = (values[StudentFields.email] ?? '').trim();
    if (email.isEmpty) {
      errors.add('Email is missing');
    } else if (!_emailPattern.hasMatch(email)) {
      errors.add('Email "$email" is not valid');
    }

    final String level = (values[StudentFields.level] ?? '').trim();
    if (level.isEmpty) {
      errors.add('Level is missing');
    } else {
      final int? parsed = int.tryParse(level);
      if (parsed == null) {
        errors.add('Level must be a number');
      } else if (parsed < 1 || parsed > 4) {
        errors.add('Level must be 1 to 4');
      }
    }

    final String credits = (values[StudentFields.credits] ?? '').trim();
    if (credits.isEmpty) {
      errors.add('Credits are missing');
    } else {
      final int? parsed = int.tryParse(credits);
      if (parsed == null) {
        errors.add('Credits must be a number');
      } else if (parsed < 0) {
        errors.add('Credits cannot be negative');
      }
    }

    if ((values[StudentFields.collegeName] ?? '').trim().isEmpty) {
      errors.add('College is missing');
    }
    if ((values[StudentFields.major] ?? '').trim().isEmpty) {
      errors.add('Major is missing');
    }

    final String gpa = (values[StudentFields.gpa] ?? '').trim();
    if (gpa.isEmpty) {
      errors.add('GPA is missing');
    } else {
      final double? parsed = double.tryParse(gpa);
      if (parsed == null) {
        errors.add('GPA must be a number');
      } else if (parsed < 0 || parsed > 4) {
        errors.add('GPA must be between 0 and 4');
      }
    }

    final String phone = (values[StudentFields.phone] ?? '').trim();
    if (phone.isNotEmpty && !_phonePattern.hasMatch(phone)) {
      errors.add('Phone "$phone" is not valid');
    }

    return errors;
  }
}

/// CSV / TSV reading, kept here so the preview logic can be tested without a
/// file picker.
class StudentCsv {
  static const String comma = ',';
  static const String semicolon = ';';
  static const String tab = '\t';

  /// Parses delimited text: quoted cells, "" escapes, CRLF, a UTF-8 BOM and
  /// blank lines. The delimiter is detected from the header unless given.
  static List<List<String>> parse(String input, {String? delimiter}) {
    String text = input;
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    if (text.trim().isEmpty) return const [];

    final String separator = delimiter ?? detectDelimiter(text);
    final List<List<String>> rows = [];
    List<String> row = <String>[];
    final StringBuffer field = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < text.length; i++) {
      final String character = text[i];

      if (inQuotes) {
        if (character == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          field.write(character);
        }
        continue;
      }

      if (character == '"' && field.toString().trim().isEmpty) {
        field.clear();
        inQuotes = true;
        continue;
      }
      if (character == separator) {
        row.add(field.toString().trim());
        field.clear();
        continue;
      }
      if (character == '\r') {
        continue;
      }
      if (character == '\n') {
        row.add(field.toString().trim());
        field.clear();
        rows.add(row);
        row = <String>[];
        continue;
      }
      field.write(character);
    }

    row.add(field.toString().trim());
    rows.add(row);

    return rows
        .where((List<String> cells) => cells.any((String c) => c.isNotEmpty))
        .toList();
  }

  /// Picks the delimiter that appears most often outside quotes on the header
  /// line. Falls back to a comma.
  static String detectDelimiter(String text) {
    final String firstLine = text.split('\n').first;
    final Map<String, int> counts = {comma: 0, semicolon: 0, tab: 0};
    bool inQuotes = false;

    for (int i = 0; i < firstLine.length; i++) {
      final String character = firstLine[i];
      if (character == '"') {
        inQuotes = !inQuotes;
        continue;
      }
      if (inQuotes) continue;
      if (counts.containsKey(character)) {
        counts[character] = counts[character]! + 1;
      }
    }

    String best = comma;
    counts.forEach((String delimiter, int count) {
      if (count > counts[best]!) best = delimiter;
    });
    return best;
  }
}

/// Temporary passwords for imported accounts. Firebase Auth only asks for six
/// characters, but a longer random one is worth the keystrokes because the
/// admin has to hand it over once.
class StudentPassword {
  static const String alphabet =
      'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789';

  static String generate({int length = 12, Random? random}) {
    final Random source = random ?? Random.secure();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < length; i++) {
      buffer.write(alphabet[source.nextInt(alphabet.length)]);
    }
    return buffer.toString();
  }
}
