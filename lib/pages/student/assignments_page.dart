import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/submission_state.dart';
import '../../services/assignment_service.dart';
import 'package:cic_hub/l10n/l10n.dart';

/// Student: the assignments of one course, and submitting work for them.
class StudentAssignmentsPage extends StatefulWidget {
  const StudentAssignmentsPage({super.key, required this.course});

  final Map<String, dynamic> course;

  @override
  State<StudentAssignmentsPage> createState() => _StudentAssignmentsPageState();
}

class _StudentAssignmentsPageState extends State<StudentAssignmentsPage> {
  final AssignmentService _service = AssignmentService();
  String get _courseId => widget.course['id'].toString();

  Future<String> _studentId() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return '';
    final doc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
    return (doc.data()?['profileId'] ?? '').toString();
  }

  Future<void> _submit(
    Map<String, dynamic> assignment,
    Map<String, dynamic>? existing,
  ) async {
    final textController = TextEditingController(
      text: existing?['text']?.toString() ?? '',
    );
    final urlController = TextEditingController(
      text: existing?['fileUrl']?.toString() ?? '',
    );

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Submit: ${assignment['title'] ?? ''}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: textController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: context.l10n.yourAnswer,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlController,
                  decoration: InputDecoration(
                    labelText: context.l10n.linkToYourWorkOptional,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.l10n.submit),
              ),
            ],
          ),
    );

    if (save == true) {
      final studentId = await _studentId();
      await _service.submit(
        assignmentId: assignment['id'].toString(),
        courseId: _courseId,
        studentId: studentId,
        text: textController.text,
        fileUrl: urlController.text,
        existingSubmissionId: existing?['id']?.toString(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.submitted)),
        );
      }
    }
    textController.dispose();
    urlController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.course['code']} assignments')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.assignmentsStream(_courseId, onlyPublished: true),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final assignments = snapshot.data!;
          if (assignments.isEmpty) {
            return Center(child: Text(context.l10n.noAssignmentsYet));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              final maxPoints = (assignment['maxPoints'] as num?)?.toInt() ?? 10;
              final dynamic due = assignment['dueAt'];
              final DateTime? dueDate =
                  due is Timestamp ? due.toDate() : null;

              return Card(
                child: StreamBuilder<Map<String, dynamic>?>(
                  stream: _service.mySubmissionStream(
                    assignment['id'].toString(),
                  ),
                  builder: (context, submissionSnapshot) {
                    final submission = submissionSnapshot.data;
                    final bool graded = submission?['score'] != null;

                    return ExpansionTile(
                      title: Text(assignment['title']?.toString() ?? 'Assignment'),
                      subtitle: Text(
                        [
                          dueDate == null
                              ? '$maxPoints pts'
                              : 'Due ${DateFormat('d MMM yyyy').format(dueDate)} · $maxPoints pts',
                          submissionStateLabel(submission, maxPoints: maxPoints),
                        ].join(' · '),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((assignment['description'] ?? '')
                                  .toString()
                                  .isNotEmpty)
                                Text(assignment['description'].toString()),
                              const SizedBox(height: 12),
                              if (submission == null)
                                Text(context.l10n.notSubmittedYet)
                              else
                                Text(
                                  graded
                                      ? 'Graded ${submission['score']}/$maxPoints'
                                          '${(submission['feedback'] ?? '').toString().isEmpty ? '' : ' · ${submission['feedback']}'}'
                                      : 'Submitted - waiting for a grade',
                                ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FilledButton.icon(
                                  onPressed: () => _submit(assignment, submission),
                                  icon: const Icon(Icons.upload_file, size: 18),
                                  label: Text(
                                    submission == null ? 'Submit' : 'Update submission',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
