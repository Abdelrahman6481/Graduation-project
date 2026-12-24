import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'dashboard_user.dart';
import 'pages/announcements_page.dart';
import 'pages/approvals_page.dart';
import 'pages/attendance_page.dart';
import 'pages/courses_page.dart';
import 'pages/exam_schedules_page.dart';
import 'pages/import_students_page.dart';
import 'pages/my_records_page.dart';
import 'pages/overview_page.dart';
import 'pages/students_page.dart';
import 'pages/support_tickets_page.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

import 'settings_dialog.dart';

class _Tab {
  /// The label is a function of the localisations, not a fixed string, so the
  /// rail follows the language the user picked.
  final String Function(AppLocalizations l10n) label;
  final IconData icon;
  final Widget page;

  const _Tab(this.label, this.icon, this.page);
}

/// Role-based shell. The tabs are chosen from the role in `users/{uid}` - the
/// same document the mobile app and the Firestore rules use - so a student
/// never sees the admin tabs, and the rules would refuse them anyway.
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.user});

  final DashboardUser user;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _index = 0;

  List<_Tab> get _tabs {
    final DashboardUser user = widget.user;
    final List<_Tab> tabs = <_Tab>[
      _Tab(
        (AppLocalizations l10n) => l10n.overview,
        Icons.dashboard_outlined,
        OverviewPage(user: user),
      ),
      _Tab(
        (AppLocalizations l10n) => l10n.courses,
        Icons.menu_book_outlined,
        CoursesPage(user: user),
      ),
    ];

    if (user.isAdmin) {
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.students,
          Icons.people_outline,
          StudentsPage(user: user),
        ),
      );
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.importStudents,
          Icons.upload_file_outlined,
          ImportStudentsPage(user: user),
        ),
      );
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.approvals,
          Icons.fact_check_outlined,
          ApprovalsPage(user: user),
        ),
      );
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.exams,
          Icons.event_note_outlined,
          ExamSchedulesPage(user: user),
        ),
      );
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.tickets,
          Icons.confirmation_number_outlined,
          SupportTicketsPage(user: user),
        ),
      );
    }

    // Attendance is the one staff screen instructors get too: the rules let
    // both roles read and write it, and the app's instructor screens already
    // record attendance.
    if (user.isAdmin || user.isInstructor) {
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.attendance,
          Icons.how_to_reg_outlined,
          AttendancePage(user: user),
        ),
      );
    }

    if (user.isAdmin || user.isInstructor) {
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.announcements,
          Icons.campaign_outlined,
          AnnouncementsPage(user: user),
        ),
      );
    }

    if (user.isStudent) {
      tabs.add(
        _Tab(
          (AppLocalizations l10n) => l10n.myRecords,
          Icons.receipt_long_outlined,
          MyRecordsPage(user: user),
        ),
      );
    }

    return tabs;
  }

  @override
  Widget build(BuildContext context) {
    final List<_Tab> tabs = _tabs;
    final int index = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text('CIC Hub - ${widget.user.name}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Chip(
              avatar: const Icon(Icons.badge_outlined, size: 18),
              label: Text(widget.user.role),
            ),
          ),
          IconButton(
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => showDashboardSettings(context),
          ),
          IconButton(
            tooltip: context.l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: index,
            onDestinationSelected:
                (value) => setState(() {
                  _index = value;
                }),
            labelType: NavigationRailLabelType.all,
            destinations:
                tabs
                    .map(
                      (tab) => NavigationRailDestination(
                        icon: Icon(tab.icon),
                        label: Text(tab.label(context.l10n)),
                      ),
                    )
                    .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: tabs[index].page),
        ],
      ),
    );
  }
}
