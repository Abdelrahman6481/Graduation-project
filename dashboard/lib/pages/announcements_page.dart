import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../dashboard_user.dart';
import '../notification_writer.dart';

/// Staff: read the announcement feed and publish a new one.
///
/// Same document shape the mobile admin screen writes, so an announcement
/// posted here shows up in the app and the other way round:
///   title, content, category, date, isUrgent
class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key, required this.user});

  final DashboardUser user;

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  /// Same list the mobile admin screen offers, so a category created here
  /// filters the same way in the app.
  static const List<String> _categories = [
    'General',
    'Exams',
    'Events',
    'Projects',
    'Deadlines',
  ];

  Future<void> _create() async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String category = _categories.first;
    bool urgent = false;

    final bool? save = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('New announcement'),
                  content: SizedBox(
                    width: 520,
                    child: SingleChildScrollView(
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
                            controller: contentController,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              labelText: 'Content',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: category,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                _categories
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text(value),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (value) => setDialogState(() {
                                  category = value ?? category;
                                }),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Mark as urgent'),
                            value: urgent,
                            onChanged:
                                (value) => setDialogState(() {
                                  urgent = value;
                                }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Publish'),
                    ),
                  ],
                ),
          ),
    );

    if (save == true &&
        titleController.text.trim().isNotEmpty &&
        contentController.text.trim().isNotEmpty) {
      final DocumentReference<Map<String, dynamic>> reference =
          await FirebaseFirestore.instance.collection('announcements').add({
            'title': titleController.text.trim(),
            'content': contentController.text.trim(),
            'category': category,
            'isUrgent': urgent,
            'date': FieldValue.serverTimestamp(),
            'createdBy': FirebaseAuth.instance.currentUser?.uid,
          });

      // Tell the students. A failed notification never undoes the post.
      final DashboardNotifications notifications = DashboardNotifications();
      await notifications.quietly(
        () => notifications.notifyAnnouncement(
          announcementId: reference.id,
          title: titleController.text.trim(),
          category: category,
          urgent: urgent,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement published')),
        );
      }
    }
    titleController.dispose();
    contentController.dispose();
  }

  Future<void> _delete(String id) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Delete announcement?'),
            content: const Text('It disappears from the app for everyone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('announcements')
          .doc(id)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('New announcement'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance
                .collection('announcements')
                .orderBy('date', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load announcements: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No announcements yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final dynamic date = data['date'];
              final DateTime? posted = date is Timestamp ? date.toDate() : null;
              final bool urgent = data['isUrgent'] == true;

              return ListTile(
                leading: Icon(
                  urgent ? Icons.priority_high : Icons.campaign_outlined,
                  color: urgent ? Theme.of(context).colorScheme.error : null,
                ),
                title: Text(data['title']?.toString() ?? ''),
                subtitle: Text(
                  '${data['category'] ?? 'General'}'
                  '${posted == null ? '' : ' · ${DateFormat('d MMM yyyy, HH:mm').format(posted)}'}'
                  '\n${data['content'] ?? ''}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(docs[index].id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
