import 'dart:math';

import 'package:cic_hub_dashboard/student_import.dart';
import 'package:cic_hub_dashboard/student_import_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const String header =
      'id,name,email,level,credits,collegeName,major,gpa,phone,address';

  String csv(List<String> lines) => <String>[header, ...lines].join('\n');

  group('StudentCsv.parse', () {
    test('reads a plain sheet', () {
      final List<List<String>> table = StudentCsv.parse(
        csv(<String>[
          '1001,Ali Hassan,ali@example.com,1,0,Engineering,CS,3.2,01000000000,Cairo',
          '1002,Mona Adel,mona@example.com,2,18,Engineering,CS,3.5,,Giza',
        ]),
      );

      expect(table.length, 3);
      expect(table.first.first, 'id');
      expect(table[1][1], 'Ali Hassan');
      expect(table[2][8], '');
    });

    test('keeps commas and quotes inside quoted cells', () {
      final List<List<String>> table = StudentCsv.parse(
        '"id","name","email","level","credits","collegeName","major","gpa"\n'
        '1001,"Hassan, Ali","ali@example.com",1,0,"Engineering","CS",3.2\n'
        '1002,"He said ""hi""","mona@example.com",2,18,"Engineering","CS",3.5\n',
      );

      expect(table[1][1], 'Hassan, Ali');
      expect(table[2][1], 'He said "hi"');
    });

    test('handles CRLF, a BOM and blank lines', () {
      final List<List<String>> table = StudentCsv.parse(
        '\uFEFF$header\r\n'
        '1001,Ali,ali@example.com,1,0,Engineering,CS,3.2,,\r\n'
        '\r\n'
        '1002,Mona,mona@example.com,2,18,Engineering,CS,3.5,,\r\n',
      );

      expect(table.length, 3);
      expect(table.first.first, 'id');
      expect(table[2].first, '1002');
    });

    test('detects a semicolon or tab separated file', () {
      expect(StudentCsv.detectDelimiter('id;name;email'), ';');
      expect(StudentCsv.detectDelimiter('id\tname\temail'), '\t');
      expect(StudentCsv.detectDelimiter('id,name,email'), ',');

      final List<List<String>> table = StudentCsv.parse(
        'id;name;email;level;credits;collegeName;major;gpa\n'
        '1001;Ali;ali@example.com;1;0;Engineering;CS;3.2\n',
      );
      expect(table[1][1], 'Ali');
    });

    test('an empty file parses to nothing', () {
      expect(StudentCsv.parse(''), isEmpty);
      expect(StudentCsv.parse('   \n  '), isEmpty);
    });
  });

  group('StudentImportBuilder header mapping', () {
    test('accepts the header spellings people actually use', () {
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: StudentCsv.parse(
          'Student ID,Full Name,Email Address,Year,Credit Hours,Faculty,'
          'Department,GPA\n'
          '1001,Ali Hassan,ali@example.com,1,0,Engineering,CS,3.2\n',
        ),
      );

      expect(preview.missingColumns, isEmpty);
      expect(preview.readyCount, 1);
      final StudentImportRow row = preview.rows.single;
      expect(row.id, '1001');
      expect(row.name, 'Ali Hassan');
      expect(row.values[StudentFields.collegeName], 'Engineering');
    });

    test('reports the required columns the file is missing', () {
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: StudentCsv.parse('id,name,email\n1001,Ali,ali@example.com\n'),
      );

      expect(
        preview.missingColumns,
        containsAll(<String>[
          StudentFields.level,
          StudentFields.credits,
          StudentFields.collegeName,
          StudentFields.major,
          StudentFields.gpa,
        ]),
      );
      expect(preview.hasMissingColumns, isTrue);
    });
  });

  group('StudentImportBuilder validation', () {
    StudentImportPreview previewFor(List<String> lines) =>
        StudentImportBuilder.build(table: StudentCsv.parse(csv(lines)));

    test('a complete row is ready and builds the student document', () {
      final StudentImportPreview preview = previewFor(<String>[
        '1001,Ali Hassan,ali@example.com,1,0,Engineering,CS,3.2,01000000000,Cairo',
      ]);

      final StudentImportRow row = preview.rows.single;
      expect(row.status, ImportRowStatus.ready);
      expect(row.errors, isEmpty);

      final Map<String, dynamic> profile = row.studentProfile();
      expect(profile['id'], '1001');
      expect(profile['level'], 1);
      expect(profile['credits'], 0);
      expect(profile['gpa'], 3.2);
      expect(profile['collegeName'], 'Engineering');
      expect(profile['totalPoints'], 0);
      expect(profile.containsKey('lastLogin'), isFalse);
    });

    test('level outside 1-4 is rejected, like the app form', () {
      final StudentImportPreview preview = previewFor(<String>[
        '1001,Ali,ali@example.com,5,0,Engineering,CS,3.2,,',
      ]);
      expect(preview.rows.single.status, ImportRowStatus.invalid);
      expect(preview.rows.single.reason, contains('Level must be 1 to 4'));
    });

    test('GPA, id, email and credits are checked', () {
      final StudentImportPreview preview = previewFor(<String>[
        'abc,Ali,ali@example.com,1,0,Engineering,CS,3.2,,',
        '1002,Mona,not-an-email,2,18,Engineering,CS,3.5,,',
        '1003,Sara,sara@example.com,3,-4,Engineering,CS,4.6,,',
        '1004,Nour,nour@example.com,4,20,Engineering,CS,3.0,,',
      ]);

      expect(preview.rows[0].reason, contains('Student ID must be a number'));
      expect(preview.rows[1].reason, contains('is not valid'));
      expect(preview.rows[2].reason, contains('Credits cannot be negative'));
      expect(preview.rows[2].reason, contains('GPA must be between 0 and 4'));
      expect(preview.rows[3].status, ImportRowStatus.ready);
      expect(preview.invalidCount, 3);
      expect(preview.readyCount, 1);
    });

    test('missing name, college and major are reported together', () {
      final StudentImportPreview preview = previewFor(<String>[
        '1001,,ali@example.com,1,0,,,3.2,,',
      ]);
      final String reason = preview.rows.single.reason;
      expect(reason, contains('Name is missing'));
      expect(reason, contains('College is missing'));
      expect(reason, contains('Major is missing'));
    });

    test('a bad phone number is rejected but an empty one is fine', () {
      final StudentImportPreview preview = previewFor(<String>[
        '1001,Ali,ali@example.com,1,0,Engineering,CS,3.2,abc,',
        '1002,Mona,mona@example.com,1,0,Engineering,CS,3.2,,',
      ]);

      expect(preview.rows[0].reason, contains('is not valid'));
      expect(preview.rows[1].status, ImportRowStatus.ready);
    });
  });

  group('StudentImportBuilder duplicates', () {
    test('flags a repeated id and email inside the same file', () {
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: StudentCsv.parse(
          csv(<String>[
            '1001,Ali,ali@example.com,1,0,Engineering,CS,3.2,,',
            '1001,Mona,mona@example.com,1,0,Engineering,CS,3.2,,',
            '1002,Sara,ali@example.com,1,0,Engineering,CS,3.2,,',
          ]),
        ),
      );

      expect(preview.rows[0].status, ImportRowStatus.ready);
      expect(preview.rows[1].status, ImportRowStatus.duplicateInFile);
      expect(preview.rows[1].reason, contains('appears twice'));
      expect(preview.rows[2].status, ImportRowStatus.duplicateInFile);
      expect(preview.readyCount, 1);
      expect(preview.duplicateCount, 2);
    });

    test('flags ids and emails Firestore already has, case-insensitively', () {
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: StudentCsv.parse(
          csv(<String>[
            '1001,Ali,ali@example.com,1,0,Engineering,CS,3.2,,',
            '2002,Mona,MONA@Example.com,1,0,Engineering,CS,3.2,,',
            '3003,Sara,sara@example.com,1,0,Engineering,CS,3.2,,',
          ]),
        ),
        existingIds: <String>{'1001'},
        existingEmails: <String>{'mona@example.com'},
      );

      expect(preview.rows[0].status, ImportRowStatus.duplicateInDatabase);
      expect(preview.rows[0].reason, contains('already exists'));
      expect(preview.rows[1].status, ImportRowStatus.duplicateInDatabase);
      expect(preview.rows[1].reason, contains('already has an account'));
      expect(preview.rows[2].status, ImportRowStatus.ready);
    });

    test('an invalid row does not reserve its id for later rows', () {
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: StudentCsv.parse(
          csv(<String>[
            '1001,Ali,ali@example.com,9,0,Engineering,CS,3.2,,',
            '1001,Ali,ali@example.com,1,0,Engineering,CS,3.2,,',
          ]),
        ),
      );

      expect(preview.rows[0].status, ImportRowStatus.invalid);
      // The id was still seen, so the second row is a duplicate of the first.
      expect(preview.rows[1].status, ImportRowStatus.duplicateInFile);
    });
  });

  group('StudentPassword', () {
    test('generates the requested length from the safe alphabet', () {
      final String password = StudentPassword.generate(
        random: Random(7),
      );
      expect(password.length, 12);
      expect(
        password.split('').every((String c) => StudentPassword.alphabet.contains(c)),
        isTrue,
      );
      // Firebase Auth wants at least six characters.
      expect(password.length, greaterThanOrEqualTo(6));
    });

    test('is not the same twice', () {
      final Set<String> generated = <String>{
        for (int i = 0; i < 20; i++) StudentPassword.generate(),
      };
      expect(generated.length, greaterThan(1));
    });
  });

  group('buildCredentialCsv', () {
    test('lists only the created accounts and quotes awkward values', () {
      final StudentImportRow row = StudentImportRow(
        rowNumber: 2,
        values: <String, String>{
          StudentFields.id: '1001',
          StudentFields.name: 'Hassan, Ali',
          StudentFields.email: 'ali@example.com',
        },
      );
      final StudentImportRow failedRow = StudentImportRow(
        rowNumber: 3,
        values: <String, String>{
          StudentFields.id: '1002',
          StudentFields.name: 'Mona',
          StudentFields.email: 'mona@example.com',
        },
      );

      final String csvText = buildCredentialCsv(<ImportedStudent>[
        ImportedStudent(
          row: row,
          uid: 'uid-1',
          password: 'Abc123456789',
          profileWritten: true,
          indexWritten: true,
        ),
        ImportedStudent(row: failedRow, error: 'That email already has an account'),
      ]);

      expect(csvText.split('\n').first, 'studentId,name,email,password');
      expect(csvText, contains('1001,"Hassan, Ali",ali@example.com,Abc123456789'));
      expect(csvText, isNot(contains('mona@example.com')));
    });
  });
}
