import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @announcementPublished.
  ///
  /// In en, this message translates to:
  /// **'Announcement published'**
  String get announcementPublished;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @approvals.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvals;

  /// No description provided for @askAnAdministratorToFinishTheAccountSetup.
  ///
  /// In en, this message translates to:
  /// **'Ask an administrator to finish the account setup.'**
  String get askAnAdministratorToFinishTheAccountSetup;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignments;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get authInvalidCredentials;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get authInvalidEmail;

  /// No description provided for @authLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get authLoginFailed;

  /// No description provided for @authMissingRole.
  ///
  /// In en, this message translates to:
  /// **'This account is missing its role. Please contact the administration.'**
  String get authMissingRole;

  /// No description provided for @authNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection and try again.'**
  String get authNetworkError;

  /// No description provided for @authNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'This account is not set up in the app yet. Please contact the administration.'**
  String get authNotSetUp;

  /// No description provided for @authProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'Your profile could not be found. Please contact the administration.'**
  String get authProfileMissing;

  /// No description provided for @authResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the reset link. Check the email address.'**
  String get authResetFailed;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to {email}'**
  String authResetSent(String email);

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get authTooManyRequests;

  /// No description provided for @authUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Please contact the administration.'**
  String get authUserDisabled;

  /// No description provided for @banned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get banned;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @changeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @createACourseBeforeSchedulingAnExam.
  ///
  /// In en, this message translates to:
  /// **'Create a course before scheduling an exam.'**
  String get createACourseBeforeSchedulingAnExam;

  /// No description provided for @dashboardSetupBody.
  ///
  /// In en, this message translates to:
  /// **'The dashboard needs its own Firebase Web App registration before it can sign anyone in.'**
  String get dashboardSetupBody;

  /// No description provided for @dashboardStaffAndStudentsSignInWithThe.
  ///
  /// In en, this message translates to:
  /// **'Dashboard - staff and students sign in with the same account as the app.'**
  String get dashboardStaffAndStudentsSignInWithThe;

  /// No description provided for @dateYYYYMMDD.
  ///
  /// In en, this message translates to:
  /// **'Date (YYYY-MM-DD)'**
  String get dateYYYYMMDD;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Delete announcement?'**
  String get deleteAnnouncement;

  /// No description provided for @deleteExam.
  ///
  /// In en, this message translates to:
  /// **'Delete exam'**
  String get deleteExam;

  /// No description provided for @durationEG2Hours.
  ///
  /// In en, this message translates to:
  /// **'Duration (e.g. 2 hours)'**
  String get durationEG2Hours;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @everythingElseAuthRolesAndTheQueriesIs.
  ///
  /// In en, this message translates to:
  /// **'Everything else - auth, roles and the queries - is already wired.'**
  String get everythingElseAuthRolesAndTheQueriesIs;

  /// No description provided for @examDeleted.
  ///
  /// In en, this message translates to:
  /// **'Exam deleted'**
  String get examDeleted;

  /// No description provided for @examSchedule2.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule'**
  String get examSchedule2;

  /// No description provided for @exams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get exams;

  /// No description provided for @instructors.
  ///
  /// In en, this message translates to:
  /// **'Instructors'**
  /// In en, this message translates to:
  /// **'Import students'**
  String get importStudents;

  /// No description provided for @instructors.
  ///
  /// In en, this message translates to:
  /// **'Instructors'**
  String get instructors;

  /// No description provided for @itDisappearsFromTheAppForEveryone.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the app for everyone.'**
  String get itDisappearsFromTheAppForEveryone;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get languageSystem;

  /// No description provided for @markAsUrgent2.
  ///
  /// In en, this message translates to:
  /// **'Mark as urgent'**
  String get markAsUrgent2;

  /// No description provided for @module.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get module;

  /// No description provided for @myAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'My attendance records'**
  String get myAttendanceRecords;

  /// No description provided for @myPublishedResults.
  ///
  /// In en, this message translates to:
  /// **'My published results'**
  String get myPublishedResults;

  /// No description provided for @myRecords.
  ///
  /// In en, this message translates to:
  /// **'My records'**
  String get myRecords;

  /// No description provided for @newAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get newAnnouncement;

  /// No description provided for @newExam.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get newExam;

  /// No description provided for @noActiveRegistrationsForThisCourse.
  ///
  /// In en, this message translates to:
  /// **'No active registrations for this course.'**
  String get noActiveRegistrationsForThisCourse;

  /// No description provided for @noAnnouncementsYet.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet.'**
  String get noAnnouncementsYet;

  /// No description provided for @noAssignmentsInThisCourseYet.
  ///
  /// In en, this message translates to:
  /// **'No assignments in this course yet.'**
  String get noAssignmentsInThisCourseYet;

  /// No description provided for @noCoursesYet.
  ///
  /// In en, this message translates to:
  /// **'No courses yet.'**
  String get noCoursesYet;

  /// No description provided for @noExamsScheduledYet.
  ///
  /// In en, this message translates to:
  /// **'No exams scheduled yet.'**
  String get noExamsScheduledYet;

  /// No description provided for @noMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials.'**
  String get noMaterials;

  /// No description provided for @noModulesInThisCourseYet.
  ///
  /// In en, this message translates to:
  /// **'No modules in this course yet.'**
  String get noModulesInThisCourseYet;

  /// No description provided for @noPublishedResultsYet.
  ///
  /// In en, this message translates to:
  /// **'No published results yet.'**
  String get noPublishedResultsYet;

  /// No description provided for @noRepliesYet.
  ///
  /// In en, this message translates to:
  /// **'No replies yet.'**
  String get noRepliesYet;

  /// No description provided for @noStudentsMatch.
  ///
  /// In en, this message translates to:
  /// **'No students match.'**
  String get noStudentsMatch;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting. '**
  String get nothingWaiting;

  /// No description provided for @oneStepLeft.
  ///
  /// In en, this message translates to:
  /// **'One step left'**
  String get oneStepLeft;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @publishThisResult.
  ///
  /// In en, this message translates to:
  /// **'Publish this result?'**
  String get publishThisResult;

  /// No description provided for @publishingHereIsTheSameActionAsApproving.
  ///
  /// In en, this message translates to:
  /// **'Publishing here is the same action as approving in the mobile app.'**
  String get publishingHereIsTheSameActionAsApproving;

  /// No description provided for @registerFirstHint.
  ///
  /// In en, this message translates to:
  /// **'You are not registered in any course yet. Register for a course first, then come back here.'**
  String get registerFirstHint;

  /// No description provided for @registrations.
  ///
  /// In en, this message translates to:
  /// **'Registrations'**
  String get registrations;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @replySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent'**
  String get replySent;

  /// No description provided for @replyToTheStudent.
  ///
  /// In en, this message translates to:
  /// **'Reply to the student'**
  String get replyToTheStudent;

  /// No description provided for @resourcesAccessBody.
  ///
  /// In en, this message translates to:
  /// **'You can access these resources through your university account. Login with your student ID and password to browse the full collection.'**
  String get resourcesAccessBody;

  /// No description provided for @resultPublished.
  ///
  /// In en, this message translates to:
  /// **'Result published'**
  String get resultPublished;

  /// No description provided for @resultsWaitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Results waiting for approval'**
  String get resultsWaitingForApproval;

  /// No description provided for @room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get room;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @searchByNameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get searchByNameOrEmail;

  /// No description provided for @semesterFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get semesterFall;

  /// No description provided for @semesterSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get semesterSpring;

  /// No description provided for @semesterSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get semesterSummer;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @signIn2.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn2;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get statusResolved;

  /// No description provided for @studentRole.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get studentRole;

  /// No description provided for @students.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get students;

  /// No description provided for @supportTickets.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get supportTickets;

  /// No description provided for @theDashboardNeedsItsOwnFirebaseWebApp.
  ///
  /// In en, this message translates to:
  /// **'The dashboard needs its own Firebase Web App registration '**
  String get theDashboardNeedsItsOwnFirebaseWebApp;

  /// No description provided for @theStudentWillSeeThisGradeInThe.
  ///
  /// In en, this message translates to:
  /// **'The student will see this grade in the app immediately.'**
  String get theStudentWillSeeThisGradeInThe;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone'**
  String get themeSystem;

  /// No description provided for @tickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get tickets;

  /// No description provided for @timeHHMM.
  ///
  /// In en, this message translates to:
  /// **'Time (HH:MM)'**
  String get timeHHMM;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @validationEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get validationEnterEmail;

  /// No description provided for @validationEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get validationEnterPassword;

  /// No description provided for @validationEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validationEnterValidEmail;

  /// No description provided for @yourAccountHasBeenBannedPleaseContactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your account has been banned. Please contact admin.'**
  String get yourAccountHasBeenBannedPleaseContactAdmin;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
