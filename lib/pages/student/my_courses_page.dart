import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'course_materials_page.dart';

/// Student: the courses this account is registered in.
///
/// The list comes from the student's own active registrations, and each course
/// opens the published modules, materials and assignments the instructors
/// already write. Only documents the Firestore rules let a student read are
/// touched here.
class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Future<List<Map<String, dynamic>>> _courses;

  @override
  void initState() {
    super.initState();
    _courses = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return const [];

    final registrations =
        await _firestore
            .collection('courseRegistrations')
            .where('studentUid', isEqualTo: user.uid)
            .get();

    final Set<String> seen = {};
    final List<Map<String, dynamic>> courses = [];

    for (final doc in registrations.docs) {
      final data = doc.data();
      final String status = (data['status'] ?? '').toString();
      // Approved courses open; ones still waiting for the administration are
      // listed so the student can see the request did not disappear.
      if (status != 'active' && status != 'pending') continue;
      final String courseId = (data['courseId'] ?? '').toString();
      if (courseId.isEmpty || !seen.add(courseId)) continue;

      final course = await _firestore.collection('courses').doc(courseId).get();
      if (!course.exists) continue;
      courses.add({
        'id': courseId,
        ...?course.data(),
        'pending': status == 'pending',
      });
    }

    courses.sort(
      (a, b) => (a['code'] ?? '')
          .toString()
          .compareTo((b['code'] ?? '').toString()),
    );
    return courses;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My courses')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _courses,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load your courses: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = snapshot.data!;
          if (courses.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You are not registered in any course yet. '
                  'Register for a course first, then come back here. A course '
                  'you asked for shows here while it waits for approval.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh:
                () async => setState(() {
                  _courses = _load();
                }),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: courses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final course = courses[index];
                final bool pending = course['pending'] == true;
                return Card(
                  child: ListTile(
                    leading: Icon(
                      pending
                          ? Icons.hourglass_empty
                          : Icons.menu_book_outlined,
                    ),
                    title: Text(
                      '${course['code'] ?? ''} - ${course['name'] ?? 'Course'}',
                    ),
                    subtitle: Text(
                      pending
                          ? 'Pending approval by the administration'
                          : [
                              course['instructor'] ?? '',
                              course['credits'] == null
                                  ? ''
                                  : '${course['credits']} credits',
                            ].where((part) => part.toString().isNotEmpty).join(' · '),
                    ),
                    trailing:
                        pending ? null : const Icon(Icons.chevron_right),
                    onTap:
                        pending
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          CourseMaterialsPage(course: course),
                                ),
                              ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
