import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Student view. Reads only documents that carry this account's uid, which is
/// exactly what the Firestore rules allow.
class MyRecordsPage extends StatelessWidget {
  const MyRecordsPage({super.key, required this.user});

  final DashboardUser user;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.myPublishedResults,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirebaseFirestore.instance
                      .collection('studentResults')
                      .where('studentUid', isEqualTo: user.uid)
                      .where('isPublished', isEqualTo: true)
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
                  return Center(child: Text(context.l10n.noPublishedResultsYet));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    return ListTile(
                      leading: const Icon(Icons.grade_outlined),
                      title: Text(
                        '${data['courseCode'] ?? ''} — ${data['courseName'] ?? ''}',
                      ),
                      subtitle: Text(
                        'grade ${data['letterGrade'] ?? '-'} · total ${data['totalGrade'] ?? '-'}',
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
