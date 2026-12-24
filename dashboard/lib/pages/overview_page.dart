import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../dashboard_user.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Counts straight from the collections the mobile app already writes.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key, required this.user});

  final DashboardUser user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(context.l10n.overview, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          user.isStudent
              ? 'Your academic snapshot.'
              : 'Live counts from Firestore.',
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            if (!user.isStudent)
              _CounterCard(
                collection: 'students',
                label: context.l10n.students,
                icon: Icons.people_outline,
              ),
            if (!user.isStudent)
              _CounterCard(
                collection: 'instructors',
                label: context.l10n.instructors,
                icon: Icons.school_outlined,
              ),
            _CounterCard(
              collection: 'courses',
              label: context.l10n.courses,
              icon: Icons.menu_book_outlined,
            ),
            if (!user.isStudent)
              _CounterCard(
                collection: 'courseRegistrations',
                label: context.l10n.registrations,
                icon: Icons.how_to_reg_outlined,
              ),
            if (user.isAdmin)
              _PendingResultsCard(),
            if (user.isStudent)
              _CounterCard(
                collection: 'attendance',
                field: 'studentUid',
                value: user.uid,
                label: context.l10n.myAttendanceRecords,
                icon: Icons.event_available_outlined,
              ),
          ],
        ),
      ],
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({
    required this.collection,
    required this.label,
    required this.icon,
    this.field,
    this.value,
  });

  final String collection;
  final String label;
  final IconData icon;
  final String? field;
  final String? value;

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection(collection);
    if (field != null && value != null) {
      query = query.where(field!, isEqualTo: value);
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        final String count =
            snapshot.hasError
                ? '—'
                : snapshot.hasData
                ? '${snapshot.data!.docs.length}'
                : '…';
        return Card(
          child: SizedBox(
            width: 220,
            height: 120,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon),
                  const Spacer(),
                  Text(count, style: Theme.of(context).textTheme.headlineMedium),
                  Text(label),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PendingResultsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance
              .collection('studentResults')
              .where('isPublished', isEqualTo: false)
              .snapshots(),
      builder: (context, snapshot) {
        final String count =
            snapshot.hasError
                ? '—'
                : snapshot.hasData
                ? '${snapshot.data!.docs.length}'
                : '…';
        return Card(
          child: SizedBox(
            width: 220,
            height: 120,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.fact_check_outlined),
                  const Spacer(),
                  Text(count, style: Theme.of(context).textTheme.headlineMedium),
                  Text(context.l10n.resultsWaitingForApproval),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
