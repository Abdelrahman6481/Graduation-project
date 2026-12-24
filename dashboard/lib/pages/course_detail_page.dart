import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../dashboard_user.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// One course, read-only: its content (modules + materials) and its
/// assignments with how many submissions each one has.
class CourseDetailPage extends StatelessWidget {
  const CourseDetailPage({super.key, required this.user, required this.course});

  final DashboardUser user;
  final Map<String, dynamic> course;

  String get _courseId => course['id'].toString();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${course['code'] ?? ''} — ${course['name'] ?? ''}'),
          bottom: TabBar(
            tabs: [
              Tab(text: context.l10n.content, icon: Icon(Icons.folder_open)),
              Tab(text: context.l10n.assignments, icon: Icon(Icons.assignment_outlined)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ContentTab(courseId: _courseId),
            _AssignmentsTab(courseId: _courseId),
          ],
        ),
      ),
    );
  }
}

class _ContentTab extends StatelessWidget {
  const _ContentTab({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    final modules =
        FirebaseFirestore.instance
            .collection('courses')
            .doc(courseId)
            .collection('modules')
            .snapshots();
    final materials =
        FirebaseFirestore.instance
            .collection('courses')
            .doc(courseId)
            .collection('materials')
            .snapshots();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: modules,
      builder: (context, moduleSnapshot) {
        if (moduleSnapshot.hasError) {
          return Center(
            child: Text('Could not load content: ${moduleSnapshot.error}'),
          );
        }
        if (!moduleSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final moduleDocs = moduleSnapshot.data!.docs;
        if (moduleDocs.isEmpty) {
          return Center(child: Text(context.l10n.noModulesInThisCourseYet));
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: materials,
          builder: (context, materialSnapshot) {
            final materialDocs = materialSnapshot.data?.docs ?? const [];

            return ListView(
              padding: const EdgeInsets.all(16),
              children:
                  moduleDocs.map((moduleDoc) {
                    final module = moduleDoc.data();
                    final items =
                        materialDocs
                            .map((doc) => doc.data())
                            .where((data) => data['moduleId'] == moduleDoc.id)
                            .toList();
                    return Card(
                      child: ExpansionTile(
                        title: Text(module['title']?.toString() ?? 'Module'),
                        subtitle: Text(
                          '${items.length} item(s) · '
                          '${module['published'] == true ? 'visible' : 'hidden'}',
                        ),
                        children:
                            items.isEmpty
                                ? [
                                  Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text(context.l10n.noMaterials),
                                  ),
                                ]
                                : items
                                    .map(
                                      (item) => ListTile(
                                        leading: const Icon(Icons.link),
                                        title: Text(
                                          item['title']?.toString() ?? '',
                                        ),
                                        subtitle: Text(
                                          item['url']?.toString() ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: Text(
                                          item['type']?.toString() ?? '',
                                        ),
                                      ),
                                    )
                                    .toList(),
                      ),
                    );
                  }).toList(),
            );
          },
        );
      },
    );
  }
}

class _AssignmentsTab extends StatelessWidget {
  const _AssignmentsTab({required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance
              .collection('assignments')
              .where('courseId', isEqualTo: courseId)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load assignments: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Text(context.l10n.noAssignmentsInThisCourseYet),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final dynamic due = data['dueAt'];
            final DateTime? dueDate = due is Timestamp ? due.toDate() : null;

            return ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: Text(data['title']?.toString() ?? 'Assignment'),
              subtitle: Text(
                dueDate == null
                    ? '${data['maxPoints'] ?? '-'} pts'
                    : 'Due ${DateFormat('d MMM yyyy').format(dueDate)} · ${data['maxPoints'] ?? '-'} pts',
              ),
              trailing: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream:
                    FirebaseFirestore.instance
                        .collection('submissions')
                        .where('assignmentId', isEqualTo: docs[index].id)
                        .snapshots(),
                builder: (context, submissionSnapshot) {
                  final count = submissionSnapshot.data?.docs.length;
                  return Text(count == null ? '…' : '$count submitted');
                },
              ),
            );
          },
        );
      },
    );
  }
}
