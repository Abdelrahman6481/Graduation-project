import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../pages/notifications_page.dart';
import '../services/notification_service.dart';

/// The bell in the app bars: shows how many notifications are unread and opens
/// the notification centre.
///
/// The count is a live Firestore query, so a notification written while the app
/// is open bumps the badge without a reload.
class NotificationBell extends StatefulWidget {
  const NotificationBell({
    super.key,
    this.iconColor = Colors.black,
    this.service,
  });

  final Color iconColor;

  /// Injected in tests; the app uses the default instance.
  final NotificationService? service;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  late final NotificationService _service =
      widget.service ?? NotificationService();

  void _open() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const NotificationsPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<int>(
      stream: _service.unreadCountStream(uid),
      builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
        final int unread = snapshot.data ?? 0;
        return IconButton(
          tooltip: unread == 0 ? 'Notifications' : '$unread unread',
          onPressed: _open,
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: Icon(
              unread > 0 ? Icons.notifications : Icons.notifications_none,
              color: widget.iconColor,
            ),
          ),
        );
      },
    );
  }
}
