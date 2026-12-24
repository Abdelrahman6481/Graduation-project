import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import '../notification_writer.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Admin only: the results instructors submitted and nobody has approved yet.
/// Approving publishes the result to the student, exactly like the admin screen
/// in the mobile app: `isPublished`, `publishedAt` and `updatedAt`.
class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key, required this.user});

  final DashboardUser user;

  Future<void> _approve(BuildContext context, String resultId) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(context.l10n.publishThisResult),
            content: Text(context.l10n.theStudentWillSeeThisGradeInThe,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.l10n.publish),
              ),
            ],
          ),
    );
    if (confirmed != true) return;

    // Read it first: the notification needs the grade and the course, and the
    // update below does not change them.
    final DocumentSnapshot<Map<String, dynamic>> resultDoc =
        await FirebaseFirestore.instance
            .collection('studentResults')
            .doc(resultId)
            .get();
    final Map<String, dynamic> resultData = resultDoc.data() ?? const {};

    await FirebaseFirestore.instance
        .collection('studentResults')
        .doc(resultId)
        .update({
          'isPublished': true,
          'publishedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'publishedBy': FirebaseAuth.instance.currentUser?.uid,
        });

    // Tell the student. A failed notification never undoes the publish.
    final DashboardNotifications notifications = DashboardNotifications();
    await notifications.quietly(() async {
      String studentUid = (resultData['studentUid'] ?? '').toString();
      if (studentUid.isEmpty) {
        studentUid =
            await notifications.uidForStudentId(
              (resultData['studentId'] ?? '').toString(),
            ) ??
            '';
      }
      return notifications.notifyResultPublished(
        resultId: resultId,
        studentUid: studentUid,
        courseCode: (resultData['courseCode'] ?? '').toString(),
        courseName: (resultData['courseName'] ?? '').toString(),
        letterGrade: (resultData['letterGrade'] ?? '').toString(),
        totalGrade: (resultData['totalGrade'] as num?) ?? 0,
      );
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.resultPublished)),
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
          Text(context.l10n.resultsWaitingForApproval,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(context.l10n.publishingHereIsTheSameActionAsApproving,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirebaseFirestore.instance
                      .collection('studentResults')
                      .where('isPublished', isEqualTo: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load results: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Center(child: Text(context.l10n.nothingWaiting));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    return ListTile(
                      leading: const Icon(Icons.fact_check_outlined),
                      title: Text(
                        '${data['courseCode'] ?? ''} — ${data['courseName'] ?? ''}',
                      ),
                      subtitle: Text(
                        'student ${data['studentId'] ?? '-'} · instructor ${data['instructorName'] ?? '-'}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${data['totalGrade'] ?? '-'}'),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: () => _approve(context, docs[index].id),
                            child: Text(context.l10n.publish),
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
