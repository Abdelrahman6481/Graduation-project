# University Management System

## Project Overview

This University Management System is a comprehensive Flutter application designed to streamline academic processes for students, instructors, and administrators. The application connects to Firebase Firestore for data storage and management, providing a real-time, cloud-based solution for university operations.

## Key Features

### For Students
- **Course Registration**: Browse and register for available courses
- **Attendance Tracking**: View attendance records for enrolled courses
- **Grade Viewing**: Access approved course grades and GPA calculations
- **Exam Schedule**: View upcoming exams with locations and times
- **Payment Management**: Make payments and view financial status
- **Support & Help Desk**: Submit support tickets and access FAQs

### For Instructors
- **Course Management**: View and manage assigned courses
- **Attendance Recording**: Take and edit attendance for classes
- **Grade Management**: Record, edit, and submit student grades for approval
- **Results Submission**: Submit course results for administrative approval
- **Schedule Viewing**: Access teaching schedule and classroom information

### For Administrators
- **Student Management**: Add, edit, and manage student records
- **Instructor Management**: Add, edit, and manage instructor profiles
- **Course Administration**: Create and manage course offerings
- **Results Approval**: Review and approve/reject submitted grades
- **Announcement Management**: Create and publish announcements
- **Support Ticket Management**: Handle student and instructor support requests

## Technical Architecture

### Frontend
- **Framework**: Flutter for cross-platform mobile development
- **State Management**: Stateful widgets with setState for UI updates
- **Navigation**: Tab-based navigation with context-based routing
- **UI Components**: Custom widgets for consistent design language

### Backend
- **Database**: Firebase Firestore for NoSQL document storage
- **Authentication**: Firebase Authentication for secure user access
- **Storage**: Firebase Storage for document and image storage
- **Cloud Functions**: For complex backend operations (future implementation)

### Data Models
- **User Models**: Student, Instructor, and Admin profiles
- **Academic Models**: Courses, Registrations, Attendance, and Results
- **Support Models**: Tickets, Announcements, and Payments

## Database Structure

### Collections
- **students**: Student profiles and academic information
- **instructors**: Instructor profiles and teaching assignments
- **admins**: Administrative user accounts
- **courses**: Course details, schedules, and instructor assignments
- **courseRegistrations**: Student course enrollments
- **attendance**: Student attendance records
- **studentResults**: Course grades and academic performance
- **announcements**: System-wide and targeted announcements
- **supportTickets**: Help requests and their resolution status
- **payments**: Student payment records and financial transactions
- **grades**: Grades entered by instructors, awaiting admin approval
- **users**: One document per signed-in account - `{ role, profileId }`, the
  bridge between Firebase Auth and the profile collections
- **studentUids**: Numeric student id -> Auth uid, so staff screens can stamp
  records with the owner's uid
- **chatHistory**: AI chat messages, scoped to the student who wrote them
- **notifications**: One document per user per event - the in-app notification
  centre. Written by staff actions (publishing a result, posting an
  announcement, grading) and read by the recipient. See
  `docs/notifications-and-import.md`.

## Key Workflows

### Grade Management Workflow
1. Instructors enter grades for students in their courses
2. Instructors submit grades for administrative approval
3. Administrators review submitted grades
4. Administrators approve or reject grades with feedback
5. Approved grades become visible to students
6. Grade data is used to calculate student GPA and academic standing

### Attendance Management Workflow
1. Instructors record attendance for each class session
2. Students can view their attendance records
3. Attendance data is analyzed for reporting and intervention

### Course Registration Workflow
1. Administrators create and publish course offerings
2. Students browse available courses
3. Students register for courses within credit limits
4. Registration data populates class rosters for instructors

### Notification Workflow
1. A staff action writes one `notifications/{id}` document per recipient
   (result published, announcement posted, assignment created or graded)
2. The bell in the app bar counts the unread ones and opens the list
3. Opening an entry marks it read; "Mark all read" clears the badge

There is no FCM and no Cloud Functions: the app reads the same collection it
writes. See `docs/notifications-and-import.md`.

### Bulk Student Import
1. An admin uploads a CSV or Excel sheet in the dashboard's Import tab
2. The preview classifies every row (ready, invalid, duplicate) before anything
   is written
3. Confirming creates the Auth account, `students/{id}` and `studentUids/{id}`
   for each ready row, and shows the generated passwords once

## Implementation Details

### Authentication System
- **Firebase Authentication** (email + password). No password is ever stored in
  Firestore.
- After sign-in the app reads `users/{uid}` = `{ role, profileId }` and loads the
  profile from `students/`, `instructors/` or `admins/`, so one account maps to
  exactly one role.
- Firestore security rules read the same `users/{uid}` document to decide what
  the caller may read and write.
- **App Check** (Play Integrity / DeviceCheck, debug provider in debug builds)
  protects the Gemini calls made through Firebase AI Logic.

### Real-time Updates
- Firestore listeners for immediate UI updates
- Optimistic UI updates for responsive user experience

### Offline Capability
- Data caching for offline access to critical information
- Synchronization when connection is restored

## Project Structure

```
lib/
├── main.dart                       # Entry point: Firebase + App Check
├── models/
│   └── firestore_models.dart       # Firestore data models
├── pages/
│   ├── auth/                       # Splash, login, instructor login
│   ├── student/                    # Student dashboard and screens
│   ├── instructor/                 # Instructor dashboard, grade entry
│   ├── admin/                      # Admin dashboard, finance, approvals
│   └── support/                    # Help desk, tickets, FAQ
├── services/
│   ├── auth_service.dart           # Firebase Auth sign-in, roles, reset mail
│   ├── account_service.dart        # Creates Auth accounts from admin screens
│   ├── student_directory.dart      # studentId -> uid, for staff-written docs
│   ├── firestore_service.dart      # Firestore reads and writes
│   └── chat_service.dart           # Gemini through Firebase AI Logic
└── ...

tool/                               # One-off Admin SDK scripts (not shipped)
├── migrate_to_firebase_auth.js     # Auth migration + studentUid backfill
└── create_admin.js                 # Create an admin account

docs/                               # Phase notes and rollout orders

dashboard/                          # Flutter web dashboard (separate app)
├── lib/                            # auth gate, role routing, pages
└── test/                           # unit tests
```

## Future Enhancements

### Done recently
- Firebase Authentication with role-based rules (no passwords in Firestore)
- Least-privilege access to every student-owned record
- Gemini through Firebase AI Logic with App Check (no API key in the app)
- Course content: modules and materials, authored by instructors
- Assignment lifecycle: create, submit, grade
- Web dashboard for staff and students

### Planned Features
- **File uploads**: the materials and submissions currently take a URL; Cloud
  Storage rules are already in place for `courses/{courseId}/**`
- **Advanced Analytics**: Dashboards for academic performance trends
- **Mobile Notifications**: Push notifications for important updates
- **Calendar Integration**: Sync academic events with device calendars
- **Quizzes**: question banks and attempts
- **Biometric Authentication**: Fingerprint and face recognition login

### Technical Improvements
- **State Management Upgrade**: Implement Provider or Bloc pattern
- **Performance Optimization**: Implement pagination and lazy loading
- **Testing Coverage**: Expand unit and integration test coverage
- **Accessibility Enhancements**: Improve screen reader support and keyboard navigation

## Installation and Setup

### Prerequisites
- Flutter 3.50.4 or newer (Dart 3.14+)
- JDK 17 or newer for the Android build
- A Firebase project with Firestore, Authentication, App Check and AI Logic
  enabled
- The Firebase CLI (`npm i -g firebase-tools`) for deploying rules and indexes
- Node.js, only if you need the scripts in `tool/`

### Android toolchain

`android/` is already on the versions Flutter 3.50 requires, so a plain
`flutter run` works with no manual edits:

| Component | Version | Where |
| --- | --- | --- |
| Gradle | 9.5.0 | `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | 9.3.1 | `android/settings.gradle.kts` |
| Kotlin Gradle Plugin | 2.4.20 | `android/settings.gradle.kts` |
| Java source/target | 17 | `android/app/build.gradle.kts` |
| compileSdk | 37 (Flutter 3.50's own default is 36) | `android/app/build.gradle.kts` |
| NDK | `flutter.ndkVersion` (28.2.13676358 on Flutter 3.50) | `android/app/build.gradle.kts` |

`compileSdk` sits above Flutter's default because `androidx.core` 1.19.0 and
`flutter_local_notifications` both require API 37. Core library desugaring is
enabled in the same file (needed by `flutter_local_notifications`, backed by
`com.android.tools:desugar_jdk_libs:2.1.5`). `targetSdk` still follows Flutter.

AGP 9 enables its new DSL and built-in Kotlin by default, but the Firebase
Flutter plugins this app depends on are not migrated to built-in Kotlin yet, so
`android/gradle.properties` keeps the Flutter 3.50 template flags
`android.newDsl=false` and `android.builtInKotlin=false`. Removing them without
migrating every plugin will break the build.

### Setup Steps
1. Clone the repository and run `flutter pub get`.
2. Add the project's `google-services.json` (Android) and
   `GoogleService-Info.plist` (iOS).
3. In the Firebase console: Authentication -> enable Email/Password; AI Logic ->
   Get started -> Gemini Developer API; App Check -> register the app and add
   the debug token from one debug run.
4. `flutter run` on a device or emulator.

No API keys live in the source. The AI chat goes through Firebase AI Logic, so
there is no `GEMINI_API_KEY` to set and nothing to leak from the APK.

### Deploying the backend
```bash
firebase deploy --only firestore:indexes   # composite indexes the app queries need
firebase deploy --only firestore:rules     # only after the matching app build is live
```

## The web dashboard

`dashboard/` is a second Flutter app (web only) over the same Firebase project
and the same `users/{uid}` role model - no second login system, no separate data.

```bash
cd dashboard
flutter pub get
flutter run -d chrome
```

What it does today: sign-in with the same accounts, role-based tabs, live
overview counts, the student list (admin), the course catalogue, a per-course
page with the course content and its assignments, **publishing a result**
(admin - the same action as approving in the app), and **publishing an
announcement** (staff - same document shape the app reads). Everything else is
read-only on purpose.

Before deploying it, add the hosting domain to Authentication -> Settings ->
Authorized domains, otherwise sign-in fails with `auth/unauthorized-domain`.

## Tests

```bash
flutter test              # app: course content model parsing
cd dashboard && flutter test   # dashboard: role helpers
```

Small on purpose: they cover the pure logic that a wrong change would silently
break. Anything that needs Firestore or Auth is checked by running the app.

## Security

- All data access requires Firebase Authentication; rules are in
  [`firestore.rules`](firestore.rules) and are role-based (student / instructor /
  admin) through the `users/{uid}` document.
- Documents that belong to a student carry a `studentUid` field, and rules check
  it directly, so one student cannot read another student's grades, payments,
  attendance or support tickets.
- No credentials in the repository: the Firebase Admin SDK key is git-ignored and
  the AI calls run through Firebase AI Logic with App Check instead of a bundled
  API key.
- Migration and maintenance scripts live in `tool/` and run with the Admin SDK
  from your own machine, never from the app.

See [`docs/phase1-security.md`](docs/phase1-security.md),
[`docs/phase2-least-privilege.md`](docs/phase2-least-privilege.md) and
[`docs/firebase-ai-logic.md`](docs/firebase-ai-logic.md) for what changed and in
which order to roll it out.

## Contact
For support or inquiries, please contact the development team.
