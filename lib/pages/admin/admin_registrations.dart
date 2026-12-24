import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/course_membership.dart';

/// Admin: the course registrations students have asked for.
///
/// A student's registration is written as `pending`. Approving it sets the
/// registration `active` and writes the course membership the rules check
/// before the course content becomes readable, both in one batch, so a student
/// is never approved without access or given access without approval.
class AdminRegistrationsPage extends StatefulWidget {
  const AdminRegistrationsPage({super.key});

  @override
  State<AdminRegistrationsPage> createState() => _AdminRegistrationsPageState();
}

class _AdminRegistrationsPageState extends State<AdminRegistrationsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _approve(Map<String, dynamic> registration) async {
    final String courseId = (registration['courseId'] ?? '').toString();
    final String uid = (registration['studentUid'] ?? '').toString();
    if (courseId.isEmpty || uid.isEmpty) {
      _say('This registration has no course or no student account.');
      return;
    }

    try {
      final batch = _firestore.batch();
      batch.update(
        _firestore
            .collection('courseRegistrations')
            .doc(registration['id']),
        {'status': 'active', 'approvedAt': FieldValue.serverTimestamp()},
      );
      batch.set(
        CourseMembership.reference(courseId, uid),
        CourseMembership.document(
          courseId: courseId,
          uid: uid,
          studentId: registration['studentId'],
          addedBy: CourseMembership.currentUid,
        ),
        SetOptions(merge: true),
      );
      await batch.commit();
      _say('Registration approved and the course is now open to the student.');
    } catch (e) {
      _say('Could not approve the registration: $e');
    }
  }

  Future<void> _reject(Map<String, dynamic> registration) async {
    try {
      await _firestore
          .collection('courseRegistrations')
          .doc(registration['id'])
          .delete();
      _say('Registration request removed.');
    } catch (e) {
      _say('Could not remove the request: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Course registrations',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red.shade900,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            _firestore
                .collection('courseRegistrations')
                .where('status', isEqualTo: 'pending')
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load the registrations: ${snapshot.error}',
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No registration is waiting for approval.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final registration = {'id': docs[index].id, ...docs[index].data()};
              final String studentId =
                  (registration['studentId'] ?? '').toString();
              final String courseId =
                  (registration['courseId'] ?? '').toString();
              final String section =
                  (registration['sectionId'] ?? '').toString();

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student $studentId · Course $courseId',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (section.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Section $section'),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _reject(registration),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.red.shade700,
                            ),
                            child: const Text('Reject'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _approve(registration),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[600],
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Approve'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
