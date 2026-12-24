import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Admin only. Reads the `students` collection, which the rules allow for
/// staff.
class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key, required this.user});

  final DashboardUser user;

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(context.l10n.students,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(width: 24),
              SizedBox(
                width: 280,
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: context.l10n.searchByNameOrEmail,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged:
                      (value) => setState(() {
                        _search = value.trim().toLowerCase();
                      }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream:
                  FirebaseFirestore.instance.collection('students').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load students: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs =
                    snapshot.data!.docs.where((doc) {
                      if (_search.isEmpty) return true;
                      final data = doc.data();
                      final name = (data['name'] ?? '').toString().toLowerCase();
                      final email =
                          (data['email'] ?? '').toString().toLowerCase();
                      return name.contains(_search) || email.contains(_search);
                    }).toList();

                if (docs.isEmpty) {
                  return Center(child: Text(context.l10n.noStudentsMatch));
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final data = docs[index].data();
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          (data['name'] ?? '?')
                              .toString()
                              .characters
                              .first
                              .toUpperCase(),
                        ),
                      ),
                      title: Text((data['name'] ?? 'Unnamed').toString()),
                      subtitle: Text(
                        '${data['email'] ?? ''} · level ${data['level'] ?? '-'} · ${data['major'] ?? ''}',
                      ),
                      trailing: Text('GPA ${data['gpa'] ?? '-'}'),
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
