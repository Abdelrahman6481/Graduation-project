// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get add => 'Add';

  @override
  String get allFilter => 'All';

  @override
  String get announcementPublished => 'Announcement published';

  @override
  String get announcements => 'Announcements';

  @override
  String get appearance => 'Appearance';

  @override
  String get approvals => 'Approvals';

  @override
  String get askAnAdministratorToFinishTheAccountSetup =>
      'Ask an administrator to finish the account setup.';

  @override
  String get assignments => 'Assignments';

  @override
  String get attendance => 'Attendance';

  @override
  String get authInvalidCredentials => 'Invalid email or password';

  @override
  String get authInvalidEmail => 'Please enter a valid email address';

  @override
  String get authLoginFailed => 'Sign-in failed. Please try again.';

  @override
  String get authMissingRole =>
      'This account is missing its role. Please contact the administration.';

  @override
  String get authNetworkError =>
      'Network error. Please check your connection and try again.';

  @override
  String get authNotSetUp =>
      'This account is not set up in the app yet. Please contact the administration.';

  @override
  String get authProfileMissing =>
      'Your profile could not be found. Please contact the administration.';

  @override
  String get authResetFailed =>
      'Could not send the reset link. Check the email address.';

  @override
  String authResetSent(String email) {
    return 'Password reset link sent to $email';
  }

  @override
  String get authTooManyRequests =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get authUserDisabled =>
      'This account has been disabled. Please contact the administration.';

  @override
  String get banned => 'Banned';

  @override
  String get cancel => 'Cancel';

  @override
  String get category => 'Category';

  @override
  String get changeStatus => 'Change status';

  @override
  String get close => 'Close';

  @override
  String get content => 'Content';

  @override
  String get conversation => 'Conversation';

  @override
  String get course => 'Course';

  @override
  String get courses => 'Courses';

  @override
  String get createACourseBeforeSchedulingAnExam =>
      'Create a course before scheduling an exam.';

  @override
  String get dashboardSetupBody =>
      'The dashboard needs its own Firebase Web App registration before it can sign anyone in.';

  @override
  String get dashboardStaffAndStudentsSignInWithThe =>
      'Dashboard - staff and students sign in with the same account as the app.';

  @override
  String get dateYYYYMMDD => 'Date (YYYY-MM-DD)';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAnnouncement => 'Delete announcement?';

  @override
  String get deleteExam => 'Delete exam';

  @override
  String get durationEG2Hours => 'Duration (e.g. 2 hours)';

  @override
  String get edit => 'Edit';

  @override
  String get email => 'Email';

  @override
  String get everythingElseAuthRolesAndTheQueriesIs =>
      'Everything else - auth, roles and the queries - is already wired.';

  @override
  String get examDeleted => 'Exam deleted';

  @override
  String get examSchedule2 => 'Exam schedule';

  @override
  String get exams => 'Exams';

  @override
  String get importStudents => 'Import students';

  @override
  String get instructors => 'Instructors';

  @override
  String get itDisappearsFromTheAppForEveryone =>
      'It disappears from the app for everyone.';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSystem => 'Same as the phone';

  @override
  String get markAsUrgent2 => 'Mark as urgent';

  @override
  String get module => 'Module';

  @override
  String get myAttendanceRecords => 'My attendance records';

  @override
  String get myPublishedResults => 'My published results';

  @override
  String get myRecords => 'My records';

  @override
  String get newAnnouncement => 'New announcement';

  @override
  String get newExam => 'New exam';

  @override
  String get noActiveRegistrationsForThisCourse =>
      'No active registrations for this course.';

  @override
  String get noAnnouncementsYet => 'No announcements yet.';

  @override
  String get noAssignmentsInThisCourseYet =>
      'No assignments in this course yet.';

  @override
  String get noCoursesYet => 'No courses yet.';

  @override
  String get noExamsScheduledYet => 'No exams scheduled yet.';

  @override
  String get noMaterials => 'No materials.';

  @override
  String get noModulesInThisCourseYet => 'No modules in this course yet.';

  @override
  String get noPublishedResultsYet => 'No published results yet.';

  @override
  String get noRepliesYet => 'No replies yet.';

  @override
  String get noStudentsMatch => 'No students match.';

  @override
  String get nothingWaiting => 'Nothing waiting. ';

  @override
  String get oneStepLeft => 'One step left';

  @override
  String get openSettings => 'Open settings';

  @override
  String get overview => 'Overview';

  @override
  String get password => 'Password';

  @override
  String get publish => 'Publish';

  @override
  String get publishThisResult => 'Publish this result?';

  @override
  String get publishingHereIsTheSameActionAsApproving =>
      'Publishing here is the same action as approving in the mobile app.';

  @override
  String get registerFirstHint =>
      'You are not registered in any course yet. Register for a course first, then come back here.';

  @override
  String get registrations => 'Registrations';

  @override
  String get reload => 'Reload';

  @override
  String get replySent => 'Reply sent';

  @override
  String get replyToTheStudent => 'Reply to the student';

  @override
  String get resourcesAccessBody =>
      'You can access these resources through your university account. Login with your student ID and password to browse the full collection.';

  @override
  String get resultPublished => 'Result published';

  @override
  String get resultsWaitingForApproval => 'Results waiting for approval';

  @override
  String get room => 'Room';

  @override
  String get save => 'Save';

  @override
  String get searchByNameOrEmail => 'Search by name or email';

  @override
  String get semesterFall => 'Fall';

  @override
  String get semesterSpring => 'Spring';

  @override
  String get semesterSummer => 'Summer';

  @override
  String get sendReply => 'Send reply';

  @override
  String get settings => 'Settings';

  @override
  String get signIn2 => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get status => 'Status';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusResolved => 'Resolved';

  @override
  String get studentRole => 'Student';

  @override
  String get students => 'Students';

  @override
  String get supportTickets => 'Support tickets';

  @override
  String get theDashboardNeedsItsOwnFirebaseWebApp =>
      'The dashboard needs its own Firebase Web App registration ';

  @override
  String get theStudentWillSeeThisGradeInThe =>
      'The student will see this grade in the app immediately.';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'Follow the phone';

  @override
  String get tickets => 'Tickets';

  @override
  String get timeHHMM => 'Time (HH:MM)';

  @override
  String get title => 'Title';

  @override
  String get validationEnterEmail => 'Please enter your email';

  @override
  String get validationEnterPassword => 'Please enter your password';

  @override
  String get validationEnterValidEmail => 'Please enter a valid email';

  @override
  String get yourAccountHasBeenBannedPleaseContactAdmin =>
      'Your account has been banned. Please contact admin.';
}
