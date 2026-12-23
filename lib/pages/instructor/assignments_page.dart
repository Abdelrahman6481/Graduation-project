import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/assignment_service.dart';

/// Instructor: create assignments for a course and grade the submissions.
class InstructorAssignmentsPage extends StatefulWidget {
  const InstructorAssignmentsPage({super.key, required this.course});

  final Map<String, dynamic> course;

  @override
  State<InstructorAssignmentsPage> createState() =>
      _InstructorAssignmentsPageState();
}

class _InstructorAssignmentsPageState extends State<InstructorAssignmentsPage> {
  final AssignmentService _service = AssignmentService();
  String get _courseId => widget.course['id'].toString();

  Future<void> _createAssignment() async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final pointsController = TextEditingController(text: '10');
    DateTime dueAt = DateTime.now().add(const Duration(days: 7));
    bool published = true;

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('New assignment'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: pointsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max points',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Due ${DateFormat('d MMM yyyy').format(dueAt)}',
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: dueAt,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                );
                                if (picked != null) {
                                  setDialogState(() {
                                    dueAt = picked;
                                  });
                                }
                              },
                              child: const Text('Pick date'),
                            ),
                          ],
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Visible to students'),
                          value: published,
                          onChanged:
                              (value) => setDialogState(() {
                                published = value;
                              }),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Create'),
                    ),
                  ],
                ),
          ),
    );

    if (save == true && titleController.text.trim().isNotEmpty) {
      await _service.createAssignment(
        courseId: _courseId,
        title: titleController.text,
        description: descriptionController.text,
        dueAt: dueAt,
        maxPoints: int.tryParse(pointsController.text.trim()) ?? 10,
        published: published,
      );
    }
    titleController.dispose();
    descriptionController.dispose();
    pointsController.dispose();
  }

  Future<void> _grade(Map<String, dynamic> submission, int maxPoints) async {
    final scoreController = TextEditingController(
      text: submission['score']?.toString() ?? '',
    );
    final feedbackController = TextEditingController(
      text: submission['feedback']?.toString() ?? '',
    );

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Grade ${submission['studentId'] ?? 'submission'}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: scoreController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Score (out of $maxPoints)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feedbackController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Feedback',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Save'),
              ),
            ],
          ),
    );

    if (save == true && scoreController.text.trim().isNotEmpty) {
      await _service.grade(
        submissionId: submission['id'].toString(),
        score: int.tryParse(scoreController.text.trim()) ?? 0,
        feedback: feedbackController.text,
      );
    }
    scoreController.dispose();
    feedbackController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.course['code']} assignments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createAssignment,
        icon: const Icon(Icons.add),
        label: const Text('New assignment'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.assignmentsStream(_courseId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Could not load: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final assignments = snapshot.data!;
          if (assignments.isEmpty) {
            return const Center(child: Text('No assignments yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignment = assignments[index];
              final maxPoints = (assignment['maxPoints'] as num?)?.toInt() ?? 10;
              final due = assignment['dueAt'];
              final dueText =
                  due is DateTime
                      ? DateFormat('d MMM yyyy').format(due)
                      : due != null
                      ? DateFormat('d MMM yyyy').format(
                        (due as dynamic).toDate(),
                      )
                      : 'No due date';

              return Card(
                child: ExpansionTile(
                  title: Text(assignment['title']?.toString() ?? 'Assignment'),
                  subtitle: Text(
                    'Due $dueText · $maxPoints pts · '
                    '${assignment['published'] == true ? 'visible' : 'hidden'}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed:
                        () => _service.deleteAssignment(
                          assignment['id'].toString(),
                        ),
                  ),
                  children: [
                    StreamBuilder<List<Map<String, dynamic>>>(
                      stream: _service.submissionsStream(
                        assignment['id'].toString(),
                      ),
                      builder: (context, submissionSnapshot) {
                        final submissions = submissionSnapshot.data ?? const [];
                        if (submissions.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No submissions yet.'),
                          );
                        }
                        return Column(
                          children:
                              submissions
                                  .map(
                                    (submission) => ListTile(
                                      leading: const Icon(Icons.assignment_turned_in_outlined),
                                      title: Text(
                                        'student ${submission['studentId'] ?? '-'}',
                                      ),
                                      subtitle: Text(
                                        submission['score'] == null
                                            ? 'not graded'
                                            : '${submission['score']}/$maxPoints · ${submission['feedback'] ?? ''}',
                                      ),
                                      trailing: TextButton(
                                        onPressed:
                                            () => _grade(submission, maxPoints),
                                        child: const Text('Grade'),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
