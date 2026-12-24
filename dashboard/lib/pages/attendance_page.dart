import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../attendance_utils.dart';
import '../dashboard_user.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// One student on the attendance roster for the chosen course and day.
class RosterRow {
  RosterRow({
    required this.studentId,
    required this.name,
    this.studentUid,
    this.isPresent,
  });

  final int studentId;
  final String name;
  final String? studentUid;

  /// null when nobody has marked this student for the chosen day.
  bool? isPresent;
}

/// Staff: attendance for one course on one day.
///
/// Reads and writes exactly what the mobile app does:
///   attendance/{studentId}_{courseId}_{year}-{month}-{day}
///     studentId, studentUid, courseId, date, isPresent, notes
/// The student list comes from the active courseRegistrations of the course,
/// which is the same source the instructor screen in the app uses.
class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key, required this.user});

  final DashboardUser user;

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _courses = [];
  String _courseId = '';
  DateTime _date = DateTime.now();
  List<RosterRow> _rows = [];
  bool _loadingCourses = true;
  bool _loadingRoster = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    try {
      Query<Map<String, dynamic>> query = _db.collection('courses');
      if (widget.user.isInstructor) {
        query = query.where('instructorId', isEqualTo: widget.user.profileId);
      }
      final snapshot = await query.get();
      final courses =
          snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      courses.sort(
        (a, b) => (a['code'] ?? '')
            .toString()
            .compareTo((b['code'] ?? '').toString()),
      );
      if (!mounted) return;
      setState(() {
        _courses = courses;
        _courseId = courses.isEmpty ? '' : courses.first['id'].toString();
        _loadingCourses = false;
      });
      if (_courseId.isNotEmpty) await _loadRoster();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the courses: $e';
        _loadingCourses = false;
      });
    }
  }

  Future<void> _loadRoster() async {
    final String courseId = _courseId;
    if (courseId.isEmpty) return;

    setState(() {
      _loadingRoster = true;
      _rows = [];
      _error = '';
    });

    final int? numericCourseId = int.tryParse(courseId);
    if (numericCourseId == null) {
      setState(() {
        _loadingRoster = false;
        _error =
            'Course id "$courseId" is not a number, so the app has no '
            'attendance records for it.';
      });
      return;
    }

    try {
      final registrations =
          await _db
              .collection('courseRegistrations')
              .where('courseId', isEqualTo: courseId)
              .where('status', isEqualTo: 'active')
              .get();

      final Set<int> ids = {};
      for (final doc in registrations.docs) {
        final id = int.tryParse((doc.data()['studentId'] ?? '').toString());
        if (id != null && id > 0) ids.add(id);
      }
      final sortedIds = ids.toList()..sort();

      final rows = await Future.wait(
        sortedIds.map((studentId) async {
          final student =
              await _db.collection('students').doc(studentId.toString()).get();
          final index =
              await _db
                  .collection('studentUids')
                  .doc(studentId.toString())
                  .get();
          final record =
              await _db
                  .collection('attendance')
                  .doc(
                    attendanceDocId(
                      studentId: studentId,
                      courseId: numericCourseId,
                      date: _date,
                    ),
                  )
                  .get();

          final String? uid =
              index.exists ? (index.data()?['uid'] ?? '').toString() : null;
          final Map<String, dynamic>? recordData =
              record.exists ? record.data() : null;
          return RosterRow(
            studentId: studentId,
            name: (student.data()?['name'] ?? 'Student $studentId').toString(),
            studentUid: (uid == null || uid.isEmpty) ? null : uid,
            isPresent:
                recordData == null ? null : recordData['isPresent'] == true,
          );
        }),
      );

      if (!mounted) return;
      setState(() {
        _rows = rows;
        _loadingRoster = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load the attendance records: $e';
        _loadingRoster = false;
      });
    }
  }

  Future<void> _setPresence(RosterRow row, bool isPresent) async {
    final int? courseId = int.tryParse(_courseId);
    if (courseId == null) return;
    try {
      await _db
          .collection('attendance')
          .doc(
            attendanceDocId(
              studentId: row.studentId,
              courseId: courseId,
              date: _date,
            ),
          )
          .set({
            'studentId': row.studentId,
            if (row.studentUid != null) 'studentUid': row.studentUid,
            'courseId': courseId,
            'date': Timestamp.fromDate(
              DateTime(_date.year, _date.month, _date.day),
            ),
            'isPresent': isPresent,
            'notes': '',
          }, SetOptions(merge: true));
      if (!mounted) return;
      setState(() => row.isPresent = isPresent);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save ${row.name}: $e')),
      );
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
    await _loadRoster();
  }

  @override
  Widget build(BuildContext context) {
    final int present = _rows.where((row) => row.isPresent == true).length;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.attendance,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(DateFormat('d MMM yyyy').format(_date)),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: context.l10n.reload,
                onPressed: _loadRoster,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loadingCourses)
            const LinearProgressIndicator()
          else if (_courses.isEmpty)
            Text(context.l10n.noCoursesYet)
          else
            DropdownButtonFormField<String>(
              initialValue: _courseId,
              decoration: InputDecoration(
                labelText: context.l10n.course,
                border: OutlineInputBorder(),
              ),
              items:
                  _courses
                      .map(
                        (course) => DropdownMenuItem(
                          value: course['id'].toString(),
                          child: Text(
                            '${course['code'] ?? ''} - ${course['name'] ?? ''}',
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) async {
                if (value == null) return;
                setState(() => _courseId = value);
                await _loadRoster();
              },
            ),
          const SizedBox(height: 12),
          Text('$present of ${_rows.length} present'),
          const SizedBox(height: 8),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child:
                _loadingRoster
                    ? const Center(child: CircularProgressIndicator())
                    : _rows.isEmpty
                    ? Center(
                      child: Text(context.l10n.noActiveRegistrationsForThisCourse),
                    )
                    : ListView.separated(
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final row = _rows[index];
                        return ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: Text(row.name),
                          subtitle: Text(
                            '${row.studentId} · ${attendanceLabel(row.isPresent)}',
                          ),
                          trailing: Switch(
                            value: row.isPresent ?? false,
                            onChanged: (value) => _setPresence(row, value),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
