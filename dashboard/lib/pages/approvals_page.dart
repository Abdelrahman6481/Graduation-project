import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';

/// Admin only: the results instructors submitted and nobody has approved yet.
/// Read-only here on purpose - approving stays in the mobile admin flow until
/// the dashboard has its own review UI.
class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key, required this.user});

  final DashboardUser user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Results waiting for approval',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Approve or reject from the admin screens in the mobile app for now.',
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
                  return const Center(child: Text('Nothing waiting. '));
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
                      trailing: Text('${data['totalGrade'] ?? '-'}'),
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
