import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dashboard_user.dart';
import '../student_import.dart';
import '../student_import_service.dart';

/// Admin only: create student accounts in bulk from a CSV or Excel sheet.
///
/// The flow is deliberately two-step. Reading the file only builds a preview;
/// nothing reaches Firebase until the admin presses "Create". The preview shows
/// which rows would be created, which are invalid and which collide with an
/// existing student, so a bad sheet is caught before it half-creates accounts.
class ImportStudentsPage extends StatefulWidget {
  const ImportStudentsPage({super.key, required this.user, this.service});

  final DashboardUser user;

  /// Injected in tests; the page creates its own service otherwise.
  final StudentImportService? service;

  @override
  State<ImportStudentsPage> createState() => _ImportStudentsPageState();
}

enum _Stage { empty, preview, running, done }

class _ImportStudentsPageState extends State<ImportStudentsPage> {
  late final StudentImportService _service =
      widget.service ?? StudentImportService();
  final TextEditingController _sharedPassword = TextEditingController();

  _Stage _stage = _Stage.empty;
  String? _fileName;
  String? _fileError;
  bool _readingFile = false;
  StudentImportPreview? _preview;
  bool _generatePasswords = true;
  String? _passwordError;
  ImportOutcome? _outcome;
  int _done = 0;
  int _total = 0;
  bool _stopRequested = false;

  static const List<String> _expectedColumns = [
    'id',
    'name',
    'email',
    'level',
    'credits',
    'collegeName',
    'major',
    'gpa',
    'phone (optional)',
    'address (optional)',
  ];

  @override
  void dispose() {
    _sharedPassword.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() {
      _readingFile = true;
      _fileError = null;
    });

    try {
      final PlatformFile? picked = await FilePicker.pickFile(
        dialogTitle: 'Choose a student sheet',
        type: FileType.custom,
        allowedExtensions: <String>['csv', 'txt', 'xlsx', 'xls'],
      );

      if (picked == null) {
        setState(() {
          _readingFile = false;
        });
        return;
      }

      final PlatformFile file = picked;
      final List<int> bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw 'the file is empty';
      }

      final List<List<String>> table = _tableFromFile(file.name, bytes);
      final existing = await _service.existingStudents();
      final StudentImportPreview preview = StudentImportBuilder.build(
        table: table,
        existingIds: existing.ids,
        existingEmails: existing.emails,
      );

      setState(() {
        _fileName = file.name;
        _preview = preview;
        _outcome = null;
        _stage = _Stage.preview;
        _readingFile = false;
      });
    } catch (e) {
      setState(() {
        _fileError = 'Could not read that file: $e';
        _readingFile = false;
      });
    }
  }

  List<List<String>> _tableFromFile(String name, List<int> bytes) {
    final String lower = name.toLowerCase();

    if (lower.endsWith('.xlsx') || lower.endsWith('.xls')) {
      final Excel workbook = Excel.decodeBytes(bytes);
      if (workbook.tables.isEmpty) {
        throw 'the workbook has no sheets';
      }
      final Sheet sheet = workbook.tables[workbook.tables.keys.first]!;
      return sheet.rows
          .map(
            (List<Data?> row) => row
                .map((Data? cell) => (cell?.value?.toString() ?? '').trim())
                .toList(),
          )
          .toList();
    }

    return StudentCsv.parse(utf8.decode(bytes, allowMalformed: true));
  }

  void _reset() {
    setState(() {
      _stage = _Stage.empty;
      _fileName = null;
      _preview = null;
      _outcome = null;
      _fileError = null;
      _passwordError = null;
      _done = 0;
      _total = 0;
    });
  }

  String _passwordFor(StudentImportRow row) {
    if (_generatePasswords) return StudentPassword.generate();
    return _sharedPassword.text.trim();
  }

  Future<void> _startImport() async {
    final StudentImportPreview? preview = _preview;
    if (preview == null) return;

    if (!_generatePasswords && _sharedPassword.text.trim().length < 6) {
      setState(() {
        _passwordError = 'The password needs at least 6 characters';
      });
      return;
    }
    setState(() {
      _passwordError = null;
    });

    final List<StudentImportRow> rows = preview.readyRows;
    if (rows.isEmpty) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder:
          (BuildContext context) => AlertDialog(
            title: Text('Create ${rows.length} student accounts?'),
            content: Text(
              'This creates a sign-in account and a student record for each '
              'row, and cannot be undone from here.\n\n'
              '${preview.invalidCount} invalid and ${preview.duplicateCount} '
              'duplicate rows are skipped.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Create ${rows.length}'),
              ),
            ],
          ),
    );
    if (confirmed != true) return;

    setState(() {
      _stage = _Stage.running;
      _done = 0;
      _total = rows.length;
      _stopRequested = false;
    });

    final ImportOutcome outcome = await _service.import(
      rows: rows,
      passwordFor: _passwordFor,
      shouldStop: () => _stopRequested,
      onProgress: (int done, int total) {
        if (!mounted) return;
        setState(() {
          _done = done;
          _total = total;
        });
      },
    );

    if (!mounted) return;
    setState(() {
      _outcome = outcome;
      _stage = _Stage.done;
    });
  }

  Future<void> _copyCredentials() async {
    final ImportOutcome? outcome = _outcome;
    if (outcome == null) return;
    await Clipboard.setData(
      ClipboardData(text: buildCredentialCsv(outcome.results)),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Credentials copied as CSV')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Import students',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const Spacer(),
              if (_stage != _Stage.running)
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Start over'),
                ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: _stage == _Stage.running || _readingFile
                    ? null
                    : _pickFile,
                icon: _readingFile
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.upload_file),
                label: const Text('Choose file'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'CSV or Excel. The first row is the header. Nothing is written '
            'until you confirm the preview.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Columns: ${_expectedColumns.join(', ')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_fileError != null) ...<Widget>[
            const SizedBox(height: 12),
            _Banner(
              icon: Icons.error_outline,
              color: Theme.of(context).colorScheme.errorContainer,
              text: _fileError!,
            ),
          ],
          const SizedBox(height: 16),
          Expanded(child: _body(context)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    switch (_stage) {
      case _Stage.empty:
        return const Center(
          child: Text('Pick a file to see the preview.'),
        );
      case _Stage.preview:
        return _previewView(context);
      case _Stage.running:
        return _runningView(context);
      case _Stage.done:
        return _doneView(context);
    }
  }

  Widget _previewView(BuildContext context) {
    final StudentImportPreview preview = _preview!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${_fileName ?? 'file'} · ${preview.total} rows · '
          '${preview.readyCount} ready · ${preview.invalidCount} invalid · '
          '${preview.duplicateCount} duplicate',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (preview.hasMissingColumns) ...<Widget>[
          const SizedBox(height: 12),
          _Banner(
            icon: Icons.error_outline,
            color: Theme.of(context).colorScheme.errorContainer,
            text:
                'The file is missing required columns: '
                '${preview.missingColumns.map((String f) => StudentFields.labels[f] ?? f).join(', ')}',
          ),
        ],
        const SizedBox(height: 12),
        _passwordOptions(context),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            FilledButton.icon(
              onPressed:
                  preview.readyCount == 0 || preview.hasMissingColumns
                      ? null
                      : _startImport,
              icon: const Icon(Icons.person_add_alt),
              label: Text('Create ${preview.readyCount} students'),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'Skipped rows stay in the file; fix them and upload again.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const <DataColumn>[
                    DataColumn(label: Text('Line')),
                    DataColumn(label: Text('Student ID')),
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('Level')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: preview.rows
                      .take(300)
                      .map(
                        (StudentImportRow row) => DataRow(
                          cells: <DataCell>[
                            DataCell(Text('${row.rowNumber}')),
                            DataCell(Text(row.id)),
                            DataCell(Text(row.name)),
                            DataCell(Text(row.email)),
                            DataCell(Text(row.values[StudentFields.level] ?? '')),
                            DataCell(_statusCell(row)),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
        if (preview.total > 300)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Showing the first 300 of ${preview.total} rows. All '
              '${preview.readyCount} ready rows will be imported.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _statusCell(StudentImportRow row) {
    switch (row.status) {
      case ImportRowStatus.ready:
        return const Text('Ready', style: TextStyle(color: Colors.green));
      case ImportRowStatus.invalid:
        return Text(
          'Invalid: ${row.reason}',
          style: const TextStyle(color: Colors.red),
        );
      case ImportRowStatus.duplicateInFile:
        return Text(
          'Duplicate in file: ${row.reason}',
          style: const TextStyle(color: Colors.orange),
        );
      case ImportRowStatus.duplicateInDatabase:
        return Text(
          'Already exists: ${row.reason}',
          style: const TextStyle(color: Colors.orange),
        );
    }
  }

  Widget _passwordOptions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Text('Passwords:'),
            const SizedBox(width: 16),
            ChoiceChip(
              label: const Text('Generate one per student'),
              selected: _generatePasswords,
              onSelected: (bool selected) => setState(() {
                _generatePasswords = true;
                _passwordError = null;
              }),
            ),
            const SizedBox(width: 8),
            ChoiceChip(
              label: const Text('Use one password for all'),
              selected: !_generatePasswords,
              onSelected: (bool selected) => setState(() {
                _generatePasswords = false;
              }),
            ),
          ],
        ),
        if (!_generatePasswords) ...<Widget>[
          const SizedBox(height: 8),
          SizedBox(
            width: 360,
            child: TextField(
              controller: _sharedPassword,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password for every account',
                border: const OutlineInputBorder(),
                errorText: _passwordError,
                helperText: 'At least 6 characters',
              ),
            ),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          'There is no email sending in this project, so the passwords are '
          'shown once after the import for you to hand over.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _runningView(BuildContext context) {
    final double progress = _total == 0 ? 0 : _done / _total;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 420,
            child: LinearProgressIndicator(value: progress),
          ),
          const SizedBox(height: 12),
          Text('Creating accounts: $_done of $_total'),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _stopRequested
                ? null
                : () => setState(() {
                  _stopRequested = true;
                }),
            child: const Text('Stop after this row'),
          ),
        ],
      ),
    );
  }

  Widget _doneView(BuildContext context) {
    final ImportOutcome outcome = _outcome!;
    final List<ImportedStudent> created =
        outcome.results.where((ImportedStudent r) => r.succeeded).toList();
    final List<ImportedStudent> failed =
        outcome.results.where((ImportedStudent r) => !r.succeeded).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${outcome.createdCount} created · ${outcome.failedCount} failed',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            FilledButton.icon(
              onPressed: created.isEmpty ? null : _copyCredentials,
              icon: const Icon(Icons.copy_all_outlined),
              label: const Text('Copy credentials as CSV'),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'This is the only time the generated passwords are shown. '
                'Hand them out, or have each student use "forgot password".',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: <Widget>[
              if (failed.isNotEmpty) ...<Widget>[
                Text(
                  'Not created',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (final ImportedStudent result in failed)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.error_outline, color: Colors.red),
                    title: Text(
                      '${result.row.id} · ${result.row.name} · ${result.row.email}',
                    ),
                    subtitle: Text(result.error ?? 'Unknown error'),
                  ),
                const SizedBox(height: 16),
              ],
              if (created.isNotEmpty) ...<Widget>[
                Text(
                  'Created accounts',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                for (final ImportedStudent result in created)
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    title: Text(
                      '${result.row.id} · ${result.row.name} · ${result.row.email}',
                    ),
                    subtitle: Text(
                      result.password == null
                          ? 'Created'
                          : 'Password: ${result.password}',
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
