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

  /// No description provided for @aboutThisService.
  ///
  /// In en, this message translates to:
  /// **'About this service'**
  String get aboutThisService;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @academicDegreeEGPhDProfessor.
  ///
  /// In en, this message translates to:
  /// **'Academic Degree (e.g., Ph.D., Professor)'**
  String get academicDegreeEGPhDProfessor;

  /// No description provided for @academicResults.
  ///
  /// In en, this message translates to:
  /// **'Academic Results'**
  String get academicResults;

  /// No description provided for @academicYear.
  ///
  /// In en, this message translates to:
  /// **'Academic Year'**
  String get academicYear;

  /// No description provided for @accessAllAcademicResourcesInOnePlace.
  ///
  /// In en, this message translates to:
  /// **'Access all academic resources in one place'**
  String get accessAllAcademicResourcesInOnePlace;

  /// No description provided for @accessAllUniversityServicesInOnePlace.
  ///
  /// In en, this message translates to:
  /// **'Access all university services in one place'**
  String get accessAllUniversityServicesInOnePlace;

  /// No description provided for @accessResource.
  ///
  /// In en, this message translates to:
  /// **'Access Resource'**
  String get accessResource;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add Admin'**
  String get addAdmin;

  /// No description provided for @addAnotherLecture.
  ///
  /// In en, this message translates to:
  /// **'Add Another Lecture'**
  String get addAnotherLecture;

  /// No description provided for @addCourse.
  ///
  /// In en, this message translates to:
  /// **'Add Course'**
  String get addCourse;

  /// No description provided for @addCourseLectures.
  ///
  /// In en, this message translates to:
  /// **'Add Course Lectures'**
  String get addCourseLectures;

  /// No description provided for @addExamSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add Exam Schedule'**
  String get addExamSchedule;

  /// No description provided for @addInstructor.
  ///
  /// In en, this message translates to:
  /// **'Add Instructor'**
  String get addInstructor;

  /// No description provided for @addNewAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add New Admin'**
  String get addNewAdmin;

  /// No description provided for @addNewCourse.
  ///
  /// In en, this message translates to:
  /// **'Add New Course'**
  String get addNewCourse;

  /// No description provided for @addNewExamSchedule.
  ///
  /// In en, this message translates to:
  /// **'Add New Exam Schedule'**
  String get addNewExamSchedule;

  /// No description provided for @addNewInstructor.
  ///
  /// In en, this message translates to:
  /// **'Add New Instructor'**
  String get addNewInstructor;

  /// No description provided for @addNewStudent.
  ///
  /// In en, this message translates to:
  /// **'Add New Student'**
  String get addNewStudent;

  /// No description provided for @addOneOrMoreLecturesForThisCourse.
  ///
  /// In en, this message translates to:
  /// **'Add one or more lectures for this course (optional)'**
  String get addOneOrMoreLecturesForThisCourse;

  /// No description provided for @addResponse.
  ///
  /// In en, this message translates to:
  /// **'Add Response:'**
  String get addResponse;

  /// No description provided for @addStudent.
  ///
  /// In en, this message translates to:
  /// **'Add Student'**
  String get addStudent;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @adminAddress.
  ///
  /// In en, this message translates to:
  /// **'Admin Address'**
  String get adminAddress;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Admin Email'**
  String get adminEmail;

  /// No description provided for @adminName.
  ///
  /// In en, this message translates to:
  /// **'Admin Name'**
  String get adminName;

  /// No description provided for @adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin Password'**
  String get adminPassword;

  /// No description provided for @adminPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Admin Phone Number'**
  String get adminPhoneNumber;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @aiIsTyping.
  ///
  /// In en, this message translates to:
  /// **'AI is typing...'**
  String get aiIsTyping;

  /// No description provided for @allCourseResultsPublishedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'All course results published successfully'**
  String get allCourseResultsPublishedSuccessfully;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount: '**
  String get amount;

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount Due'**
  String get amountDue;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid'**
  String get amountPaid;

  /// No description provided for @amountToPay.
  ///
  /// In en, this message translates to:
  /// **'Amount to Pay:'**
  String get amountToPay;

  /// No description provided for @announcementAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Announcement added successfully!'**
  String get announcementAddedSuccessfully;

  /// No description provided for @announcementPublished.
  ///
  /// In en, this message translates to:
  /// **'Announcement published'**
  String get announcementPublished;

  /// No description provided for @announcementRemovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Announcement removed successfully!'**
  String get announcementRemovedSuccessfully;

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

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @areYouSureYouWantToDeleteThis.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this ticket? This action cannot be undone.'**
  String get areYouSureYouWantToDeleteThis;

  /// No description provided for @areYouSureYouWantToProceedWith.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to proceed with this payment?'**
  String get areYouSureYouWantToProceedWith;

  /// No description provided for @askAnAdministratorToFinishTheAccountSetup.
  ///
  /// In en, this message translates to:
  /// **'Ask an administrator to finish the account setup.'**
  String get askAnAdministratorToFinishTheAccountSetup;

  /// No description provided for @assignCourses.
  ///
  /// In en, this message translates to:
  /// **'Assign Courses'**
  String get assignCourses;

  /// No description provided for @assignToStudent.
  ///
  /// In en, this message translates to:
  /// **'Assign to Student'**
  String get assignToStudent;

  /// No description provided for @assignedCourses.
  ///
  /// In en, this message translates to:
  /// **'Assigned Courses'**
  String get assignedCourses;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignments;

  /// No description provided for @assistantIsTyping.
  ///
  /// In en, this message translates to:
  /// **'Assistant is typing...'**
  String get assistantIsTyping;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @attendanceData.
  ///
  /// In en, this message translates to:
  /// **'Attendance Data'**
  String get attendanceData;

  /// No description provided for @attendanceFor.
  ///
  /// In en, this message translates to:
  /// **'Attendance for'**
  String get attendanceFor;

  /// No description provided for @attendanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Attendance Overview'**
  String get attendanceOverview;

  /// No description provided for @attendanceSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved successfully!'**
  String get attendanceSavedSuccessfully;

  /// No description provided for @attendanceStatus.
  ///
  /// In en, this message translates to:
  /// **'Attendance Status'**
  String get attendanceStatus;

  /// No description provided for @attendanceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Attendance updated!'**
  String get attendanceUpdated;

  /// No description provided for @authEnterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first, then tap Forgot Password.'**
  String get authEnterEmailFirst;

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

  /// No description provided for @authNotInstructor.
  ///
  /// In en, this message translates to:
  /// **'This is not an instructor account'**
  String get authNotInstructor;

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

  /// No description provided for @availableTimeSlots.
  ///
  /// In en, this message translates to:
  /// **'Available Time Slots:'**
  String get availableTimeSlots;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @backToMainLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Main Login'**
  String get backToMainLogin;

  /// No description provided for @banned.
  ///
  /// In en, this message translates to:
  /// **'Banned'**
  String get banned;

  /// No description provided for @bannedStudents.
  ///
  /// In en, this message translates to:
  /// **'Banned Students'**
  String get bannedStudents;

  /// No description provided for @browseThroughOurFrequentlyAskedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Browse through our frequently asked questions'**
  String get browseThroughOurFrequentlyAskedQuestions;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card Number'**
  String get cardNumber;

  /// No description provided for @cashPayment.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment'**
  String get cashPayment;

  /// No description provided for @cashPaymentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment Instructions'**
  String get cashPaymentInstructions;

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

  /// No description provided for @cicAssistant.
  ///
  /// In en, this message translates to:
  /// **'CIC Assistant'**
  String get cicAssistant;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @collegeName.
  ///
  /// In en, this message translates to:
  /// **'College Name'**
  String get collegeName;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @configureLectureScheduleForCourses.
  ///
  /// In en, this message translates to:
  /// **'Configure lecture schedule for courses'**
  String get configureLectureScheduleForCourses;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @confirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get confirmPayment;

  /// No description provided for @contactInformation.
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInformation;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @courseAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Course added successfully!'**
  String get courseAddedSuccessfully;

  /// No description provided for @courseAttendanceOverview.
  ///
  /// In en, this message translates to:
  /// **'Course Attendance Overview'**
  String get courseAttendanceOverview;

  /// No description provided for @courseCodeEGCS101.
  ///
  /// In en, this message translates to:
  /// **'Course Code (e.g., CS101)'**
  String get courseCodeEGCS101;

  /// No description provided for @courseContent.
  ///
  /// In en, this message translates to:
  /// **'Course content'**
  String get courseContent;

  /// No description provided for @courseIDNumeric.
  ///
  /// In en, this message translates to:
  /// **'Course ID (numeric)'**
  String get courseIDNumeric;

  /// No description provided for @courseLimitExceeded.
  ///
  /// In en, this message translates to:
  /// **'Course Limit Exceeded'**
  String get courseLimitExceeded;

  /// No description provided for @courseName.
  ///
  /// In en, this message translates to:
  /// **'Course Name'**
  String get courseName;

  /// No description provided for @coursePayment.
  ///
  /// In en, this message translates to:
  /// **'Course Payment'**
  String get coursePayment;

  /// No description provided for @courseRegistration.
  ///
  /// In en, this message translates to:
  /// **'Course Registration'**
  String get courseRegistration;

  /// No description provided for @courseRemovedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Course removed successfully!'**
  String get courseRemovedSuccessfully;

  /// No description provided for @courseWiseAttendance.
  ///
  /// In en, this message translates to:
  /// **'Course-wise Attendance'**
  String get courseWiseAttendance;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @coursesRegisteredSuccessfullyTheyWillNowAppearIn.
  ///
  /// In en, this message translates to:
  /// **'Courses registered successfully! They will now appear in your schedule.'**
  String get coursesRegisteredSuccessfullyTheyWillNowAppearIn;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @createACourseBeforeSchedulingAnExam.
  ///
  /// In en, this message translates to:
  /// **'Create a course before scheduling an exam.'**
  String get createACourseBeforeSchedulingAnExam;

  /// No description provided for @createAModuleFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a module first.'**
  String get createAModuleFirst;

  /// No description provided for @createNewAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Create New Announcement'**
  String get createNewAnnouncement;

  /// No description provided for @creditDebitCard.
  ///
  /// In en, this message translates to:
  /// **'Credit/Debit Card'**
  String get creditDebitCard;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @cumulativeGPA.
  ///
  /// In en, this message translates to:
  /// **'Cumulative GPA'**
  String get cumulativeGPA;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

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

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @dateYYYYMMDD.
  ///
  /// In en, this message translates to:
  /// **'Date (YYYY-MM-DD)'**
  String get dateYYYYMMDD;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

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

  /// No description provided for @deleteInstructor.
  ///
  /// In en, this message translates to:
  /// **'Delete Instructor'**
  String get deleteInstructor;

  /// No description provided for @deleteModule.
  ///
  /// In en, this message translates to:
  /// **'Delete module'**
  String get deleteModule;

  /// No description provided for @deleteStudent.
  ///
  /// In en, this message translates to:
  /// **'Delete Student'**
  String get deleteStudent;

  /// No description provided for @deleteTicket.
  ///
  /// In en, this message translates to:
  /// **'Delete Ticket'**
  String get deleteTicket;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @description2.
  ///
  /// In en, this message translates to:
  /// **'Description:'**
  String get description2;

  /// No description provided for @digitalLibraryResources.
  ///
  /// In en, this message translates to:
  /// **'Digital Library Resources'**
  String get digitalLibraryResources;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @downloadFeatureComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Download feature coming soon'**
  String get downloadFeatureComingSoon;

  /// No description provided for @durationEG2Hours.
  ///
  /// In en, this message translates to:
  /// **'Duration (e.g. 2 hours)'**
  String get durationEG2Hours;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editAttendanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Edit Attendance Record'**
  String get editAttendanceRecord;

  /// No description provided for @editPersonalInformation.
  ///
  /// In en, this message translates to:
  /// **'Edit Personal Information'**
  String get editPersonalInformation;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enjoyYourFreeTime.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your free time!'**
  String get enjoyYourFreeTime;

  /// No description provided for @enrollSelectedStudents.
  ///
  /// In en, this message translates to:
  /// **'Enroll Selected Students'**
  String get enrollSelectedStudents;

  /// No description provided for @enterABriefTitleForYourIssue.
  ///
  /// In en, this message translates to:
  /// **'Enter a brief title for your issue'**
  String get enterABriefTitleForYourIssue;

  /// No description provided for @enterStudentGrades.
  ///
  /// In en, this message translates to:
  /// **'Enter Student Grades'**
  String get enterStudentGrades;

  /// No description provided for @errorLoadingAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Error loading announcements'**
  String get errorLoadingAnnouncements;

  /// No description provided for @everythingElseAuthRolesAndTheQueriesIs.
  ///
  /// In en, this message translates to:
  /// **'Everything else - auth, roles and the queries - is already wired.'**
  String get everythingElseAuthRolesAndTheQueriesIs;

  /// No description provided for @examDateYYYYMMDD.
  ///
  /// In en, this message translates to:
  /// **'Exam Date (YYYY-MM-DD)'**
  String get examDateYYYYMMDD;

  /// No description provided for @examDeleted.
  ///
  /// In en, this message translates to:
  /// **'Exam deleted'**
  String get examDeleted;

  /// No description provided for @examDurationEG2Hours.
  ///
  /// In en, this message translates to:
  /// **'Exam Duration (e.g., 2 hours)'**
  String get examDurationEG2Hours;

  /// No description provided for @examLocation.
  ///
  /// In en, this message translates to:
  /// **'Exam Location'**
  String get examLocation;

  /// No description provided for @examSchedule.
  ///
  /// In en, this message translates to:
  /// **'Exam Schedule'**
  String get examSchedule;

  /// No description provided for @examSchedule2.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule'**
  String get examSchedule2;

  /// No description provided for @examScheduleAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule added successfully!'**
  String get examScheduleAddedSuccessfully;

  /// No description provided for @examScheduleDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule deleted successfully!'**
  String get examScheduleDeletedSuccessfully;

  /// No description provided for @examTimeHHMM.
  ///
  /// In en, this message translates to:
  /// **'Exam Time (HH:MM)'**
  String get examTimeHHMM;

  /// No description provided for @exams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get exams;

  /// No description provided for @existingAdmins.
  ///
  /// In en, this message translates to:
  /// **'Existing Admins'**
  String get existingAdmins;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @fillOutTheFormBelowToSubmitA.
  ///
  /// In en, this message translates to:
  /// **'Fill out the form below to submit a support ticket'**
  String get fillOutTheFormBelowToSubmitA;

  /// No description provided for @financeManagement.
  ///
  /// In en, this message translates to:
  /// **'Finance Management'**
  String get financeManagement;

  /// No description provided for @findAnswers.
  ///
  /// In en, this message translates to:
  /// **'Find Answers'**
  String get findAnswers;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @frequentlyAskedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get frequentlyAskedQuestions;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @getSupportFindAnswersOrSubmitATicket.
  ///
  /// In en, this message translates to:
  /// **'Get support, find answers, or submit a ticket'**
  String get getSupportFindAnswersOrSubmitATicket;

  /// No description provided for @goToPayment.
  ///
  /// In en, this message translates to:
  /// **'Go to Payment'**
  String get goToPayment;

  /// No description provided for @gpa0040.
  ///
  /// In en, this message translates to:
  /// **'GPA (0.0-4.0)'**
  String get gpa0040;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get grade;

  /// No description provided for @grade2.
  ///
  /// In en, this message translates to:
  /// **'Grade: '**
  String get grade2;

  /// No description provided for @gradeComponents.
  ///
  /// In en, this message translates to:
  /// **'Grade Components'**
  String get gradeComponents;

  /// No description provided for @gradeSummary.
  ///
  /// In en, this message translates to:
  /// **'Grade Summary'**
  String get gradeSummary;

  /// No description provided for @gradesSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Grades saved successfully!'**
  String get gradesSavedSuccessfully;

  /// No description provided for @gradesSubmittedToAdminForApproval.
  ///
  /// In en, this message translates to:
  /// **'Grades submitted to admin for approval!'**
  String get gradesSubmittedToAdminForApproval;

  /// No description provided for @howCanWeHelpYou.
  ///
  /// In en, this message translates to:
  /// **'How can we help you?'**
  String get howCanWeHelpYou;

  /// No description provided for @howToAccess.
  ///
  /// In en, this message translates to:
  /// **'How to access:'**
  String get howToAccess;

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @instructor.
  ///
  /// In en, this message translates to:
  /// **'Instructor'**
  String get instructor;

  /// No description provided for @instructorDashboard.
  ///
  /// In en, this message translates to:
  /// **'Instructor Dashboard'**
  String get instructorDashboard;

  /// No description provided for @instructorIDNumeric.
  ///
  /// In en, this message translates to:
  /// **'Instructor ID (numeric)'**
  String get instructorIDNumeric;

  /// No description provided for @instructorLogin.
  ///
  /// In en, this message translates to:
  /// **'Instructor Login'**
  String get instructorLogin;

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

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last Updated'**
  String get lastUpdated;

  /// No description provided for @lectureSchedule.
  ///
  /// In en, this message translates to:
  /// **'Lecture Schedule:'**
  String get lectureSchedule;

  /// No description provided for @lectures.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get lectures;

  /// No description provided for @letterGrade.
  ///
  /// In en, this message translates to:
  /// **'Letter Grade:'**
  String get letterGrade;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @libraryResources.
  ///
  /// In en, this message translates to:
  /// **'Library & Resources'**
  String get libraryResources;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @linkToYourWorkOptional.
  ///
  /// In en, this message translates to:
  /// **'Link to your work (optional)'**
  String get linkToYourWorkOptional;

  /// No description provided for @liveChat.
  ///
  /// In en, this message translates to:
  /// **'Live Chat'**
  String get liveChat;

  /// No description provided for @liveChatSupportIsComingSoonPleaseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Live chat support is coming soon! Please submit a ticket for now.'**
  String get liveChatSupportIsComingSoonPleaseSubmit;

  /// No description provided for @loadedExistingGradesForThisStudent.
  ///
  /// In en, this message translates to:
  /// **'Loaded existing grades for this student'**
  String get loadedExistingGradesForThisStudent;

  /// No description provided for @locatedInBuildingAGroundFloor.
  ///
  /// In en, this message translates to:
  /// **'Located in Building A, Ground Floor'**
  String get locatedInBuildingAGroundFloor;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logoutFromAdminAccount.
  ///
  /// In en, this message translates to:
  /// **'Logout from admin account'**
  String get logoutFromAdminAccount;

  /// No description provided for @major.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get major;

  /// No description provided for @manageLectures.
  ///
  /// In en, this message translates to:
  /// **'Manage Lectures'**
  String get manageLectures;

  /// No description provided for @markAsUrgent.
  ///
  /// In en, this message translates to:
  /// **'Mark as Urgent'**
  String get markAsUrgent;

  /// No description provided for @markAsUrgent2.
  ///
  /// In en, this message translates to:
  /// **'Mark as urgent'**
  String get markAsUrgent2;

  /// No description provided for @max8Courses.
  ///
  /// In en, this message translates to:
  /// **'Max: 8 courses'**
  String get max8Courses;

  /// No description provided for @maxPoints.
  ///
  /// In en, this message translates to:
  /// **'Max points'**
  String get maxPoints;

  /// No description provided for @module.
  ///
  /// In en, this message translates to:
  /// **'Module'**
  String get module;

  /// No description provided for @moduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Module title'**
  String get moduleTitle;

  /// No description provided for @myAttendanceRecords.
  ///
  /// In en, this message translates to:
  /// **'My attendance records'**
  String get myAttendanceRecords;

  /// No description provided for @myCourses.
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get myCourses;

  /// No description provided for @myPublishedResults.
  ///
  /// In en, this message translates to:
  /// **'My published results'**
  String get myPublishedResults;

  /// No description provided for @myRecentTickets.
  ///
  /// In en, this message translates to:
  /// **'My Recent Tickets'**
  String get myRecentTickets;

  /// No description provided for @myRecords.
  ///
  /// In en, this message translates to:
  /// **'My records'**
  String get myRecords;

  /// No description provided for @mySchedule.
  ///
  /// In en, this message translates to:
  /// **'My Schedule'**
  String get mySchedule;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameOnCard.
  ///
  /// In en, this message translates to:
  /// **'Name on card'**
  String get nameOnCard;

  /// No description provided for @needHelp.
  ///
  /// In en, this message translates to:
  /// **'Need Help?'**
  String get needHelp;

  /// No description provided for @newAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get newAnnouncement;

  /// No description provided for @newAssignment.
  ///
  /// In en, this message translates to:
  /// **'New assignment'**
  String get newAssignment;

  /// No description provided for @newExam.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get newExam;

  /// No description provided for @newMaterial.
  ///
  /// In en, this message translates to:
  /// **'New material'**
  String get newMaterial;

  /// No description provided for @newMessage.
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get newMessage;

  /// No description provided for @newModule.
  ///
  /// In en, this message translates to:
  /// **'New module'**
  String get newModule;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @noActiveRegistrationsForThisCourse.
  ///
  /// In en, this message translates to:
  /// **'No active registrations for this course.'**
  String get noActiveRegistrationsForThisCourse;

  /// No description provided for @noAdminsFound.
  ///
  /// In en, this message translates to:
  /// **'No admins found'**
  String get noAdminsFound;

  /// No description provided for @noAnnouncementsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No announcements available'**
  String get noAnnouncementsAvailable;

  /// No description provided for @noAnnouncementsFound.
  ///
  /// In en, this message translates to:
  /// **'No announcements found'**
  String get noAnnouncementsFound;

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

  /// No description provided for @noAssignmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet.'**
  String get noAssignmentsYet;

  /// No description provided for @noAttendanceDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No attendance data available'**
  String get noAttendanceDataAvailable;

  /// No description provided for @noAttendanceRecordsForThisWeekTakeAttendance.
  ///
  /// In en, this message translates to:
  /// **'No attendance records for this week. Take attendance to see records here.'**
  String get noAttendanceRecordsForThisWeekTakeAttendance;

  /// No description provided for @noClassesToday.
  ///
  /// In en, this message translates to:
  /// **'No Classes Today'**
  String get noClassesToday;

  /// No description provided for @noCoursesAssignedToManageResults.
  ///
  /// In en, this message translates to:
  /// **'No courses assigned to manage results'**
  String get noCoursesAssignedToManageResults;

  /// No description provided for @noCoursesAssignedToTakeAttendance.
  ///
  /// In en, this message translates to:
  /// **'No courses assigned to take attendance'**
  String get noCoursesAssignedToTakeAttendance;

  /// No description provided for @noCoursesAssignedToThisInstructor.
  ///
  /// In en, this message translates to:
  /// **'No courses assigned to this instructor'**
  String get noCoursesAssignedToThisInstructor;

  /// No description provided for @noCoursesAssignedToYouYet.
  ///
  /// In en, this message translates to:
  /// **'No courses assigned to you yet'**
  String get noCoursesAssignedToYouYet;

  /// No description provided for @noCoursesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No courses available'**
  String get noCoursesAvailable;

  /// No description provided for @noCoursesAvailableToAddExamSchedule.
  ///
  /// In en, this message translates to:
  /// **'No courses available to add exam schedule!'**
  String get noCoursesAvailableToAddExamSchedule;

  /// No description provided for @noCoursesAvailableToAssign.
  ///
  /// In en, this message translates to:
  /// **'No courses available to assign'**
  String get noCoursesAvailableToAssign;

  /// No description provided for @noCoursesFound.
  ///
  /// In en, this message translates to:
  /// **'No courses found'**
  String get noCoursesFound;

  /// No description provided for @noCoursesSelected.
  ///
  /// In en, this message translates to:
  /// **'No courses selected'**
  String get noCoursesSelected;

  /// No description provided for @noCoursesYet.
  ///
  /// In en, this message translates to:
  /// **'No courses yet.'**
  String get noCoursesYet;

  /// No description provided for @noExamSchedulesFound.
  ///
  /// In en, this message translates to:
  /// **'No exam schedules found'**
  String get noExamSchedulesFound;

  /// No description provided for @noExamsScheduledYet.
  ///
  /// In en, this message translates to:
  /// **'No exams scheduled yet.'**
  String get noExamsScheduledYet;

  /// No description provided for @noGradeDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No grade data available'**
  String get noGradeDataAvailable;

  /// No description provided for @noInstructorsFound.
  ///
  /// In en, this message translates to:
  /// **'No instructors found'**
  String get noInstructorsFound;

  /// No description provided for @noLectureSchedulesAvailableForThisCourse.
  ///
  /// In en, this message translates to:
  /// **'No lecture schedules available for this course'**
  String get noLectureSchedulesAvailableForThisCourse;

  /// No description provided for @noLecturesScheduled.
  ///
  /// In en, this message translates to:
  /// **'No lectures scheduled'**
  String get noLecturesScheduled;

  /// No description provided for @noLecturesScheduledForThisDay.
  ///
  /// In en, this message translates to:
  /// **'No lectures scheduled for this day'**
  String get noLecturesScheduledForThisDay;

  /// No description provided for @noLecturesScheduledForToday.
  ///
  /// In en, this message translates to:
  /// **'No lectures scheduled for today'**
  String get noLecturesScheduledForToday;

  /// No description provided for @noLecturesScheduledYet.
  ///
  /// In en, this message translates to:
  /// **'No lectures scheduled yet'**
  String get noLecturesScheduledYet;

  /// No description provided for @noMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials.'**
  String get noMaterials;

  /// No description provided for @noMaterialsYet.
  ///
  /// In en, this message translates to:
  /// **'No materials yet.'**
  String get noMaterialsYet;

  /// No description provided for @noModulesInThisCourseYet.
  ///
  /// In en, this message translates to:
  /// **'No modules in this course yet.'**
  String get noModulesInThisCourseYet;

  /// No description provided for @noModulesYetAddTheFirstOneBelow.
  ///
  /// In en, this message translates to:
  /// **'No modules yet. Add the first one below.'**
  String get noModulesYetAddTheFirstOneBelow;

  /// No description provided for @noPaymentRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No payment records found'**
  String get noPaymentRecordsFound;

  /// No description provided for @noPendingGradesToReview.
  ///
  /// In en, this message translates to:
  /// **'No pending grades to review'**
  String get noPendingGradesToReview;

  /// No description provided for @noPendingResultsToApprove.
  ///
  /// In en, this message translates to:
  /// **'No pending results to approve'**
  String get noPendingResultsToApprove;

  /// No description provided for @noPublishedResults.
  ///
  /// In en, this message translates to:
  /// **'No published results'**
  String get noPublishedResults;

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

  /// No description provided for @noResponsesYet.
  ///
  /// In en, this message translates to:
  /// **'No responses yet'**
  String get noResponsesYet;

  /// No description provided for @noResultsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No Results Available'**
  String get noResultsAvailable;

  /// No description provided for @noResultsRecordedForThisCourseYet.
  ///
  /// In en, this message translates to:
  /// **'No results recorded for this course yet'**
  String get noResultsRecordedForThisCourseYet;

  /// No description provided for @noStudentsEnrolledInThisCourse.
  ///
  /// In en, this message translates to:
  /// **'No students enrolled in this course'**
  String get noStudentsEnrolledInThisCourse;

  /// No description provided for @noStudentsFound.
  ///
  /// In en, this message translates to:
  /// **'No students found'**
  String get noStudentsFound;

  /// No description provided for @noStudentsMatch.
  ///
  /// In en, this message translates to:
  /// **'No students match.'**
  String get noStudentsMatch;

  /// No description provided for @noSubmissionsYet.
  ///
  /// In en, this message translates to:
  /// **'No submissions yet.'**
  String get noSubmissionsYet;

  /// No description provided for @noTicketsFound.
  ///
  /// In en, this message translates to:
  /// **'No tickets found'**
  String get noTicketsFound;

  /// No description provided for @noTicketsYet.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get noTicketsYet;

  /// No description provided for @notSubmittedYet.
  ///
  /// In en, this message translates to:
  /// **'Not submitted yet.'**
  String get notSubmittedYet;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @nothingInThisModuleYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this module yet.'**
  String get nothingInThisModuleYet;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting. '**
  String get nothingWaiting;

  /// No description provided for @numberOfCourses.
  ///
  /// In en, this message translates to:
  /// **'Number of Courses'**
  String get numberOfCourses;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @oneStepLeft.
  ///
  /// In en, this message translates to:
  /// **'One step left'**
  String get oneStepLeft;

  /// No description provided for @onlineServices.
  ///
  /// In en, this message translates to:
  /// **'Online Services'**
  String get onlineServices;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @ourTeamWillRespondToYourTicketSoon.
  ///
  /// In en, this message translates to:
  /// **'Our team will respond to your ticket soon'**
  String get ourTeamWillRespondToYourTicketSoon;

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

  /// No description provided for @passwordMustBeAtLeast6Characters.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMustBeAtLeast6Characters;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pasteTheLinkToTheMaterial.
  ///
  /// In en, this message translates to:
  /// **'Paste the link to the material'**
  String get pasteTheLinkToTheMaterial;

  /// No description provided for @payAtUniversityCashier.
  ///
  /// In en, this message translates to:
  /// **'Pay at university cashier'**
  String get payAtUniversityCashier;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get paymentMethods;

  /// No description provided for @paymentRequired.
  ///
  /// In en, this message translates to:
  /// **'Payment Required'**
  String get paymentRequired;

  /// No description provided for @paymentSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Payment Successful!'**
  String get paymentSuccessful;

  /// No description provided for @pendingGradeSubmissions.
  ///
  /// In en, this message translates to:
  /// **'Pending Grade Submissions'**
  String get pendingGradeSubmissions;

  /// No description provided for @pendingResults.
  ///
  /// In en, this message translates to:
  /// **'pending results'**
  String get pendingResults;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @pleaseDescribeYourIssueInDetail.
  ///
  /// In en, this message translates to:
  /// **'Please describe your issue in detail'**
  String get pleaseDescribeYourIssueInDetail;

  /// No description provided for @pleaseEnterAResponse.
  ///
  /// In en, this message translates to:
  /// **'Please enter a response'**
  String get pleaseEnterAResponse;

  /// No description provided for @pleaseFillAllFieldsCorrectly.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields correctly!'**
  String get pleaseFillAllFieldsCorrectly;

  /// No description provided for @pleaseLogInToViewYourTickets.
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your tickets'**
  String get pleaseLogInToViewYourTickets;

  /// No description provided for @pleasePayYourFeesBeforeRegisteringForCourses.
  ///
  /// In en, this message translates to:
  /// **'Please pay your fees before registering for courses.'**
  String get pleasePayYourFeesBeforeRegisteringForCourses;

  /// No description provided for @pleaseSelectAStudent.
  ///
  /// In en, this message translates to:
  /// **'Please select a student'**
  String get pleaseSelectAStudent;

  /// No description provided for @postAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Post Announcement'**
  String get postAnnouncement;

  /// No description provided for @prerequisiteRequired.
  ///
  /// In en, this message translates to:
  /// **'Prerequisite Required'**
  String get prerequisiteRequired;

  /// No description provided for @prerequisites.
  ///
  /// In en, this message translates to:
  /// **'Prerequisites'**
  String get prerequisites;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @publishAll.
  ///
  /// In en, this message translates to:
  /// **'Publish All'**
  String get publishAll;

  /// No description provided for @publishResult.
  ///
  /// In en, this message translates to:
  /// **'Publish Result'**
  String get publishResult;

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

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @recentResults.
  ///
  /// In en, this message translates to:
  /// **'Recent Results'**
  String get recentResults;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Refresh Announcements'**
  String get refreshAnnouncements;

  /// No description provided for @refreshResults.
  ///
  /// In en, this message translates to:
  /// **'Refresh Results'**
  String get refreshResults;

  /// No description provided for @refreshResults2.
  ///
  /// In en, this message translates to:
  /// **'Refresh results'**
  String get refreshResults2;

  /// No description provided for @registerFirstHint.
  ///
  /// In en, this message translates to:
  /// **'You are not registered in any course yet. Register for a course first, then come back here.'**
  String get registerFirstHint;

  /// No description provided for @registerSelectedCourses.
  ///
  /// In en, this message translates to:
  /// **'Register Selected Courses'**
  String get registerSelectedCourses;

  /// No description provided for @registeringCourses.
  ///
  /// In en, this message translates to:
  /// **'Registering courses...'**
  String get registeringCourses;

  /// No description provided for @registrations.
  ///
  /// In en, this message translates to:
  /// **'Registrations'**
  String get registrations;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removeCourse.
  ///
  /// In en, this message translates to:
  /// **'Remove Course'**
  String get removeCourse;

  /// No description provided for @removeInstructor.
  ///
  /// In en, this message translates to:
  /// **'Remove Instructor'**
  String get removeInstructor;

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

  /// No description provided for @responseAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Response added successfully'**
  String get responseAddedSuccessfully;

  /// No description provided for @responses.
  ///
  /// In en, this message translates to:
  /// **'Responses'**
  String get responses;

  /// No description provided for @resultPublished.
  ///
  /// In en, this message translates to:
  /// **'Result published'**
  String get resultPublished;

  /// No description provided for @resultPublishedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Result published successfully'**
  String get resultPublishedSuccessfully;

  /// No description provided for @resultUnpublishedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Result unpublished successfully'**
  String get resultUnpublishedSuccessfully;

  /// No description provided for @resultsWaitingForApproval.
  ///
  /// In en, this message translates to:
  /// **'Results waiting for approval'**
  String get resultsWaitingForApproval;

  /// No description provided for @resultsWillAppearHereOncePublished.
  ///
  /// In en, this message translates to:
  /// **'Results will appear here once published'**
  String get resultsWillAppearHereOncePublished;

  /// No description provided for @reviewAndApproveGradeSubmissionsFromInstructors.
  ///
  /// In en, this message translates to:
  /// **'Review and approve grade submissions from instructors'**
  String get reviewAndApproveGradeSubmissionsFromInstructors;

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

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save Attendance'**
  String get saveAttendance;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveGrades.
  ///
  /// In en, this message translates to:
  /// **'Save Grades'**
  String get saveGrades;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule:'**
  String get schedule;

  /// No description provided for @searchAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Search announcements...'**
  String get searchAnnouncements;

  /// No description provided for @searchByNameIDOrStatus.
  ///
  /// In en, this message translates to:
  /// **'Search by name, ID or status...'**
  String get searchByNameIDOrStatus;

  /// No description provided for @searchByNameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get searchByNameOrEmail;

  /// No description provided for @searchResources.
  ///
  /// In en, this message translates to:
  /// **'Search resources...'**
  String get searchResources;

  /// No description provided for @searchTickets.
  ///
  /// In en, this message translates to:
  /// **'Search tickets...'**
  String get searchTickets;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure Payment'**
  String get securePayment;

  /// No description provided for @selectACourseFromTheDropdownToManage.
  ///
  /// In en, this message translates to:
  /// **'Select a course from the dropdown to manage its lectures'**
  String get selectACourseFromTheDropdownToManage;

  /// No description provided for @selectAStudent.
  ///
  /// In en, this message translates to:
  /// **'Select a student'**
  String get selectAStudent;

  /// No description provided for @selectAnInstructor.
  ///
  /// In en, this message translates to:
  /// **'Select an instructor'**
  String get selectAnInstructor;

  /// No description provided for @selectCourse.
  ///
  /// In en, this message translates to:
  /// **'Select Course'**
  String get selectCourse;

  /// No description provided for @selectPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Select Prerequisites'**
  String get selectPrerequisites;

  /// No description provided for @selectStudent.
  ///
  /// In en, this message translates to:
  /// **'Select Student'**
  String get selectStudent;

  /// No description provided for @selectStudentLevel.
  ///
  /// In en, this message translates to:
  /// **'Select student level'**
  String get selectStudentLevel;

  /// No description provided for @selectStudentsToEnrollInThisCourse.
  ///
  /// In en, this message translates to:
  /// **'Select students to enroll in this course'**
  String get selectStudentsToEnrollInThisCourse;

  /// No description provided for @selectYourCampus.
  ///
  /// In en, this message translates to:
  /// **'Select Your Campus'**
  String get selectYourCampus;

  /// No description provided for @selectedCourseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Selected course not found!'**
  String get selectedCourseNotFound;

  /// No description provided for @semester.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get semester;

  /// No description provided for @semesterFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get semesterFall;

  /// No description provided for @semesterGPA.
  ///
  /// In en, this message translates to:
  /// **'Semester GPA'**
  String get semesterGPA;

  /// No description provided for @semesterInformation.
  ///
  /// In en, this message translates to:
  /// **'Semester Information'**
  String get semesterInformation;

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

  /// No description provided for @sendResponse.
  ///
  /// In en, this message translates to:
  /// **'Send Response'**
  String get sendResponse;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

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

  /// No description provided for @startAConversationWithAI.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation with AI'**
  String get startAConversationWithAI;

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

  /// No description provided for @studentDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Student deleted successfully!'**
  String get studentDeletedSuccessfully;

  /// No description provided for @studentGrades.
  ///
  /// In en, this message translates to:
  /// **'Student Grades'**
  String get studentGrades;

  /// No description provided for @studentID.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get studentID;

  /// No description provided for @studentIDNumeric.
  ///
  /// In en, this message translates to:
  /// **'Student ID (numeric)'**
  String get studentIDNumeric;

  /// No description provided for @studentMenu.
  ///
  /// In en, this message translates to:
  /// **'Student Menu'**
  String get studentMenu;

  /// No description provided for @studentName.
  ///
  /// In en, this message translates to:
  /// **'Student Name'**
  String get studentName;

  /// No description provided for @studentResultsManagement.
  ///
  /// In en, this message translates to:
  /// **'Student Results Management'**
  String get studentResultsManagement;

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

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitATicketIfYouNeedHelp.
  ///
  /// In en, this message translates to:
  /// **'Submit a ticket if you need help'**
  String get submitATicketIfYouNeedHelp;

  /// No description provided for @submitSupportTicket.
  ///
  /// In en, this message translates to:
  /// **'Submit Support Ticket'**
  String get submitSupportTicket;

  /// No description provided for @submitTicket.
  ///
  /// In en, this message translates to:
  /// **'Submit Ticket'**
  String get submitTicket;

  /// No description provided for @submitToAdmin.
  ///
  /// In en, this message translates to:
  /// **'Submit to Admin'**
  String get submitToAdmin;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submitted;

  /// No description provided for @sundayToThursday900AM300.
  ///
  /// In en, this message translates to:
  /// **'Sunday to Thursday\n9:00 AM - 3:00 PM'**
  String get sundayToThursday900AM300;

  /// No description provided for @supportHelpDesk.
  ///
  /// In en, this message translates to:
  /// **'Support & Help Desk'**
  String get supportHelpDesk;

  /// No description provided for @supportOptions.
  ///
  /// In en, this message translates to:
  /// **'Support Options'**
  String get supportOptions;

  /// No description provided for @supportTickets.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get supportTickets;

  /// No description provided for @takeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take Attendance'**
  String get takeAttendance;

  /// No description provided for @tapToAccess.
  ///
  /// In en, this message translates to:
  /// **'Tap to access'**
  String get tapToAccess;

  /// No description provided for @tapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Tap to select'**
  String get tapToSelect;

  /// No description provided for @theDashboardNeedsItsOwnFirebaseWebApp.
  ///
  /// In en, this message translates to:
  /// **'The dashboard needs its own Firebase Web App registration '**
  String get theDashboardNeedsItsOwnFirebaseWebApp;

  /// No description provided for @theFUTUREISYOURS.
  ///
  /// In en, this message translates to:
  /// **'THE FUTURE IS YOURS'**
  String get theFUTUREISYOURS;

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

  /// No description provided for @thisIsAnUrgentAnnouncementThatRequiresImmediate.
  ///
  /// In en, this message translates to:
  /// **'This is an urgent announcement that requires immediate attention'**
  String get thisIsAnUrgentAnnouncementThatRequiresImmediate;

  /// No description provided for @ticketDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Ticket deleted successfully'**
  String get ticketDeletedSuccessfully;

  /// No description provided for @ticketSubmittedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Ticket submitted successfully!'**
  String get ticketSubmittedSuccessfully;

  /// No description provided for @tickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get tickets;

  /// No description provided for @ticketsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Tickets by Category'**
  String get ticketsByCategory;

  /// No description provided for @ticketsByPriority.
  ///
  /// In en, this message translates to:
  /// **'Tickets by Priority'**
  String get ticketsByPriority;

  /// No description provided for @ticketsByStatus.
  ///
  /// In en, this message translates to:
  /// **'Tickets by Status'**
  String get ticketsByStatus;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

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

  /// No description provided for @todaySSchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaySSchedule;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Total Amount Due'**
  String get totalAmountDue;

  /// No description provided for @totalGrade.
  ///
  /// In en, this message translates to:
  /// **'Total Grade:'**
  String get totalGrade;

  /// No description provided for @totalStudents.
  ///
  /// In en, this message translates to:
  /// **'Total Students'**
  String get totalStudents;

  /// No description provided for @tryAdjustingYourFiltersOrSearchTerms.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your filters or search terms'**
  String get tryAdjustingYourFiltersOrSearchTerms;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @typeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get typeYourMessage;

  /// No description provided for @typeYourResponseHere.
  ///
  /// In en, this message translates to:
  /// **'Type your response here...'**
  String get typeYourResponseHere;

  /// No description provided for @unpublishResult.
  ///
  /// In en, this message translates to:
  /// **'Unpublish Result'**
  String get unpublishResult;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Status:'**
  String get updateStatus;

  /// No description provided for @urgent.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get urgent;

  /// No description provided for @urgentAnnouncementsAreHighlightedForStudents.
  ///
  /// In en, this message translates to:
  /// **'Urgent announcements are highlighted for students'**
  String get urgentAnnouncementsAreHighlightedForStudents;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @userInformation.
  ///
  /// In en, this message translates to:
  /// **'User Information:'**
  String get userInformation;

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

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @visibleToStudents.
  ///
  /// In en, this message translates to:
  /// **'Visible to students'**
  String get visibleToStudents;

  /// No description provided for @visitTheCashierOffice.
  ///
  /// In en, this message translates to:
  /// **'Visit the Cashier Office'**
  String get visitTheCashierOffice;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @welcomeBack2.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get welcomeBack2;

  /// No description provided for @welcomeToCICServices.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CIC Services'**
  String get welcomeToCICServices;

  /// No description provided for @workingHours.
  ///
  /// In en, this message translates to:
  /// **'Working Hours'**
  String get workingHours;

  /// No description provided for @youAreNotRegisteredInAnyCourseYet.
  ///
  /// In en, this message translates to:
  /// **'You are not registered in any course yet. '**
  String get youAreNotRegisteredInAnyCourseYet;

  /// No description provided for @youCanAccessTheseResourcesThroughYourUniversity.
  ///
  /// In en, this message translates to:
  /// **'You can access these resources through your university account. '**
  String get youCanAccessTheseResourcesThroughYourUniversity;

  /// No description provided for @youMustBeLoggedInToSubmitA.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to submit a ticket'**
  String get youMustBeLoggedInToSubmitA;

  /// No description provided for @yourAccountHasBeenBannedPleaseContactAdmin.
  ///
  /// In en, this message translates to:
  /// **'Your account has been banned. Please contact admin.'**
  String get yourAccountHasBeenBannedPleaseContactAdmin;

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @yourInstructorHasNotPublishedContentYet.
  ///
  /// In en, this message translates to:
  /// **'Your instructor has not published content yet.'**
  String get yourInstructorHasNotPublishedContentYet;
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
