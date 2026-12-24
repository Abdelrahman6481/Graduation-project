import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import 'course_detail_page.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Courses for everyone. An instructor sees the courses assigned to them
/// (`courses.instructorId`), which is the field the mobile app already writes.
class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key, required this.user});

  final DashboardUser user;

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('courses');
    if (user.isInstructor) {
      query = query.where('instructorId', isEqualTo: user.profileId);
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.courses, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load courses: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Center(child: Text(context.l10n.noCoursesYet));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    return ListTile(
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => CourseDetailPage(
                                    user: user,
                                    course: {'id': docs[index].id, ...data},
                                  ),
                            ),
                          ),
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(
                        '${data['code'] ?? ''} — ${data['name'] ?? 'Course'}',
                      ),
                      subtitle: Text(
                        '${data['instructor'] ?? 'No instructor'} · ${data['credits'] ?? '-'} credits',
                      ),
                      trailing: Text('${data['enrolledCount'] ?? ''}'),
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
