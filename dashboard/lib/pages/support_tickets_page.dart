import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../dashboard_user.dart';

/// Admin: the student support desk.
///
/// The documents are the ones the mobile app writes, so a ticket opened in the
/// app shows up here and a reply written here shows up in the app:
///   supportTickets/{id}
///     userId, studentUid, userName, title, description, category, priority,
///     status ('Open' | 'In Progress' | 'Resolved' | 'Closed'),
///     createdAt, updatedAt, hasNewResponse
///   supportTickets/{id}/responses/{id}
///     message, isAdmin, timestamp
class SupportTicketsPage extends StatefulWidget {
  const SupportTicketsPage({super.key, required this.user});

  final DashboardUser user;

  @override
  State<SupportTicketsPage> createState() => _SupportTicketsPageState();
}

class _SupportTicketsPageState extends State<SupportTicketsPage> {
  static const List<String> statuses = [
    'Open',
    'In Progress',
    'Resolved',
    'Closed',
  ];

  final CollectionReference<Map<String, dynamic>> _tickets =
      FirebaseFirestore.instance.collection('supportTickets');

  /// null shows every status.
  String? _filter = 'Open';

  Color _statusColor(String status) {
    switch (status) {
      case 'Open':
        return Colors.red;
      case 'In Progress':
        return Colors.orange;
      case 'Resolved':
        return Colors.green;
      case 'Closed':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _setStatus(Map<String, dynamic> ticket, String status) async {
    try {
      await _tickets.doc(ticket['id'].toString()).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ticket moved to $status')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not change the status: $e')),
      );
    }
  }

  Future<void> _open(Map<String, dynamic> ticket) async {
    final TextEditingController reply = TextEditingController();
    String status = (ticket['status'] ?? 'Open').toString();
    final String ticketId = ticket['id'].toString();
    String? error;

    await showDialog<void>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text((ticket['title'] ?? 'Ticket').toString()),
                  content: SizedBox(
                    width: 640,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              ticket['userName'] ?? 'Unknown user',
                              ticket['category'] ?? 'General',
                              ticket['priority'] ?? 'Medium',
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Text((ticket['description'] ?? '').toString()),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                statuses
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text(value),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (value) => setDialogState(() {
                                  status = value ?? status;
                                }),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Conversation',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream:
                                _tickets
                                    .doc(ticketId)
                                    .collection('responses')
                                    .orderBy('timestamp')
                                    .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Text(
                                  'Could not load the replies: ${snapshot.error}',
                                );
                              }
                              if (!snapshot.hasData) {
                                return const LinearProgressIndicator();
                              }
                              final replies = snapshot.data!.docs;
                              if (replies.isEmpty) {
                                return const Text('No replies yet.');
                              }
                              return Column(
                                children:
                                    replies.map((doc) {
                                      final data = doc.data();
                                      final bool fromStaff =
                                          data['isAdmin'] == true;
                                      final dynamic stamp = data['timestamp'];
                                      final String when =
                                          stamp is Timestamp
                                              ? DateFormat(
                                                'd MMM yyyy, HH:mm',
                                              ).format(stamp.toDate())
                                              : '';
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(
                                          fromStaff
                                              ? Icons.support_agent
                                              : Icons.person_outline,
                                        ),
                                        title: Text(
                                          (data['message'] ?? '').toString(),
                                        ),
                                        subtitle: Text(
                                          '${fromStaff ? 'Staff' : 'Student'}${when.isEmpty ? '' : ' · $when'}',
                                        ),
                                      );
                                    }).toList(),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: reply,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Reply to the student',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                    FilledButton.icon(
                      onPressed: () async {
                        if (reply.text.trim().isEmpty) {
                          setDialogState(() => error = 'Write a reply first.');
                          return;
                        }
                        try {
                          final NavigatorState navigator = Navigator.of(
                            context,
                          );
                          final ScaffoldMessengerState messenger =
                              ScaffoldMessenger.of(context);
                          await _tickets
                              .doc(ticketId)
                              .collection('responses')
                              .add({
                                'message': reply.text.trim(),
                                'isAdmin': true,
                                'timestamp': FieldValue.serverTimestamp(),
                              });
                          await _tickets.doc(ticketId).update({
                            'status': status,
                            'updatedAt': FieldValue.serverTimestamp(),
                            'hasNewResponse': true,
                          });
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Reply sent')),
                          );
                        } catch (e) {
                          setDialogState(
                            () => error = 'Could not send the reply: $e',
                          );
                        }
                      },
                      icon: const Icon(Icons.send_outlined, size: 18),
                      label: const Text('Send reply'),
                    ),
                  ],
                ),
          ),
    );

    reply.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Support tickets',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected:
                    (_) => setState(() {
                      _filter = null;
                    }),
              ),
              ...statuses.map(
                (status) => ChoiceChip(
                  label: Text(status),
                  selected: _filter == status,
                  onSelected:
                      (_) => setState(() {
                        _filter = status;
                      }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _tickets
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load tickets: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tickets =
                    snapshot.data!.docs
                        .map((doc) => {'id': doc.id, ...doc.data()})
                        .where(
                          (ticket) =>
                              _filter == null ||
                              (ticket['status'] ?? 'Open') == _filter,
                        )
                        .toList();

                if (tickets.isEmpty) {
                  return Center(
                    child: Text(
                      _filter == null
                          ? 'No tickets yet.'
                          : 'No tickets with status $_filter.',
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: tickets.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    final String status =
                        (ticket['status'] ?? 'Open').toString();
                    final dynamic created = ticket['createdAt'];
                    final String when =
                        created is Timestamp
                            ? DateFormat('d MMM yyyy').format(created.toDate())
                            : '';

                    return ListTile(
                      onTap: () => _open(ticket),
                      leading: const Icon(Icons.confirmation_number_outlined),
                      title: Text((ticket['title'] ?? 'Ticket').toString()),
                      subtitle: Text(
                        [
                          ticket['userName'] ?? 'Unknown user',
                          ticket['category'] ?? 'General',
                          ticket['priority'] ?? 'Medium',
                          when,
                        ].where((part) => part.toString().isNotEmpty).join(
                          ' · ',
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Chip(
                            label: Text(status),
                            backgroundColor: _statusColor(
                              status,
                            ).withValues(alpha: 0.15),
                            side: BorderSide(color: _statusColor(status)),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'Change status',
                            onSelected: (value) => _setStatus(ticket, value),
                            itemBuilder:
                                (context) => statuses
                                    .map(
                                      (value) => PopupMenuItem(
                                        value: value,
                                        child: Text(value),
                                      ),
                                    )
                                    .toList(),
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
