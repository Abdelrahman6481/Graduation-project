import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_notification.dart';
import '../services/notification_service.dart';

/// The notification centre: everything the signed-in user has been told, newest
/// first, with the unread ones highlighted. Opening an entry marks it read.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, this.service, this.uid});

  /// Injected in tests; the app uses the default instance.
  final NotificationService? service;

  /// Defaults to the signed-in user.
  final String? uid;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationService _service =
      widget.service ?? NotificationService();

  String get _uid =>
      widget.uid ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  bool _markingAll = false;

  Future<void> _open(AppNotification notification) async {
    if (!notification.isRead) {
      try {
        await _service.markRead(notification.id);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not mark it read: $e')),
          );
        }
      }
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder:
          (BuildContext context) => AlertDialog(
            title: Text(notification.title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notification.body),
                if (notification.createdAt != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    formatNotificationTime(notification.createdAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _markAllRead() async {
    setState(() {
      _markingAll = true;
    });
    try {
      await _service.markAllRead(_uid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not mark them read: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _markingAll = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_markingAll)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: StreamBuilder<List<AppNotification>>(
        stream: _service.streamForUser(_uid),
        builder: (
          BuildContext context,
          AsyncSnapshot<List<AppNotification>> snapshot,
        ) {
          if (snapshot.hasError) {
            return _Message(
              icon: Icons.error_outline,
              title: 'Could not load notifications',
              detail: '${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<AppNotification> notifications = snapshot.data!;
          if (notifications.isEmpty) {
            return const _Message(
              icon: Icons.notifications_none,
              title: 'Nothing here yet',
              detail:
                  'Results, announcements and assignments will show up here.',
            );
          }

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder:
                (BuildContext context, int index) => const Divider(height: 1),
            itemBuilder: (BuildContext context, int index) {
              final AppNotification notification = notifications[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      notification.isRead
                          ? Colors.grey.shade200
                          : Theme.of(context).colorScheme.primaryContainer,
                  child: Icon(
                    iconForNotificationType(notification.type),
                    color:
                        notification.isRead
                            ? Colors.grey.shade600
                            : Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(
                  notification.title,
                  style: TextStyle(
                    fontWeight:
                        notification.isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${notification.body}\n${formatNotificationTime(notification.createdAt)}',
                ),
                isThreeLine: true,
                trailing:
                    notification.isRead
                        ? null
                        : const Icon(Icons.circle, size: 10),
                onTap: () => _open(notification),
              );
            },
          );
        },
      ),
    );
  }
}

/// Icon used for each kind of notification, shared with the home screens.
IconData iconForNotificationType(AppNotificationType type) {
  switch (type) {
    case AppNotificationType.resultPublished:
      return Icons.assignment_turned_in_outlined;
    case AppNotificationType.announcement:
      return Icons.campaign_outlined;
    case AppNotificationType.assignmentCreated:
      return Icons.note_add_outlined;
    case AppNotificationType.assignmentGraded:
      return Icons.grading_outlined;
  }
}

/// "just now", "12 min ago", "3 h ago", "yesterday", then a short date.
String formatNotificationTime(DateTime? time, {DateTime? now}) {
  if (time == null) return '';
  final DateTime reference = now ?? DateTime.now();
  final Duration difference = reference.difference(time);

  if (difference.inSeconds < 60) return 'just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} h ago';
  if (difference.inDays == 1) return 'yesterday';
  if (difference.inDays < 7) return '${difference.inDays} days ago';

  final String day = time.day.toString().padLeft(2, '0');
  final String month = time.month.toString().padLeft(2, '0');
  return '$day/$month/${time.year}';
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Colors.grey.shade500),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
