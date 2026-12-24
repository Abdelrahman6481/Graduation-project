import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import '../exam_schedule_utils.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Admin: the exam timetable.
///
/// The document shape is the one the mobile admin screen writes, so an exam
/// added here shows up in the app and the other way round:
///   courseId, courseName, date ('YYYY-MM-DD'), time ('HH:MM'),
///   location, duration, createdAt
class ExamSchedulesPage extends StatefulWidget {
  const ExamSchedulesPage({super.key, required this.user});

  final DashboardUser user;

  @override
  State<ExamSchedulesPage> createState() => _ExamSchedulesPageState();
}

class _ExamSchedulesPageState extends State<ExamSchedulesPage> {
  final CollectionReference<Map<String, dynamic>> _exams =
      FirebaseFirestore.instance.collection('examSchedules');

  late Future<List<Map<String, dynamic>>> _courses;

  @override
  void initState() {
    super.initState();
    _courses = _loadCourses();
  }

  Future<List<Map<String, dynamic>>> _loadCourses() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('courses').get();
    final courses =
        snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    courses.sort(
      (a, b) => (a['code'] ?? '')
          .toString()
          .compareTo((b['code'] ?? '').toString()),
    );
    return courses;
  }

  Future<void> _showForm({Map<String, dynamic>? existing}) async {
    final courses = await _courses;
    if (!mounted) return;
    if (courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.createACourseBeforeSchedulingAnExam),
        ),
      );
      return;
    }

    final TextEditingController date = TextEditingController(
      text: (existing?['date'] ?? '').toString(),
    );
    final TextEditingController time = TextEditingController(
      text: (existing?['time'] ?? '').toString(),
    );
    final TextEditingController location = TextEditingController(
      text: (existing?['location'] ?? '').toString(),
    );
    final TextEditingController duration = TextEditingController(
      text: (existing?['duration'] ?? '').toString(),
    );
    String courseId = (existing?['courseId'] ?? courses.first['id']).toString();
    String? error;

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text(existing == null ? 'New exam' : 'Edit exam'),
                  content: SizedBox(
                    width: 520,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: courseId,
                            decoration: InputDecoration(
                              labelText: context.l10n.course,
                              border: OutlineInputBorder(),
                            ),
                            items:
                                courses
                                    .map(
                                      (course) => DropdownMenuItem(
                                        value: course['id'].toString(),
                                        child: Text(
                                          '${course['code'] ?? ''} - ${course['name'] ?? ''}',
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (value) => setDialogState(() {
                                  courseId = value ?? courseId;
                                }),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: date,
                            decoration: InputDecoration(
                              labelText: context.l10n.dateYYYYMMDD,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: time,
                            decoration: InputDecoration(
                              labelText: context.l10n.timeHHMM,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: location,
                            decoration: InputDecoration(
                              labelText: context.l10n.room,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: duration,
                            decoration: InputDecoration(
                              labelText: context.l10n.durationEG2Hours,
                              border: OutlineInputBorder(),
                            ),
                          ),
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(context.l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () {
                        final message = validateExamForm(
                          courseId: courseId,
                          date: date.text.trim(),
                          time: time.text.trim(),
                        );
                        if (message != null) {
                          setDialogState(() => error = message);
                          return;
                        }
                        Navigator.pop(context, true);
                      },
                      child: Text(existing == null ? 'Add' : 'Save'),
                    ),
                  ],
                ),
          ),
    );

    if (save == true && mounted) {
      final course = courses.firstWhere(
        (item) => item['id'].toString() == courseId,
        orElse: () => courses.first,
      );
      final data = <String, dynamic>{
        'courseId': courseId,
        'courseName': (course['name'] ?? '').toString(),
        'date': date.text.trim(),
        'time': time.text.trim(),
        'location': location.text.trim(),
        'duration': duration.text.trim(),
      };
      try {
        if (existing == null) {
          await _exams.add({
            ...data,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } else {
          await _exams.doc(existing['id'].toString()).update(data);
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Exam added' : 'Exam updated'),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save the exam: $e')),
        );
      }
    }

    date.dispose();
    time.dispose();
    location.dispose();
    duration.dispose();
  }

  Future<void> _delete(Map<String, dynamic> exam) async {
    final bool? sure = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(context.l10n.deleteExam),
            content: Text(
              'Remove the ${exam['courseName'] ?? 'exam'} exam on ${exam['date'] ?? ''}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.l10n.delete),
              ),
            ],
          ),
    );
    if (sure != true) return;
    try {
      await _exams.doc(exam['id'].toString()).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.examDeleted)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete the exam: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.l10n.examSchedule2,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showForm(),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.newExam),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _exams.orderBy('date').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load the exam schedule: ${snapshot.error}',
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Center(child: Text(context.l10n.noExamsScheduledYet));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final exam = {'id': docs[index].id, ...docs[index].data()};
                    final parts = [
                      exam['date'],
                      exam['time'],
                      exam['location'],
                      exam['duration'],
                    ].where((part) => (part ?? '').toString().trim().isNotEmpty);
                    return ListTile(
                      leading: const Icon(Icons.event_note_outlined),
                      title: Text(
                        (exam['courseName'] ?? exam['courseId'] ?? 'Exam')
                            .toString(),
                      ),
                      subtitle: Text(parts.join(' · ')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: context.l10n.edit,
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _showForm(existing: exam),
                          ),
                          IconButton(
                            tooltip: context.l10n.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(exam),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
