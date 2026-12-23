# CIC Hub - web dashboard

A Flutter web dashboard over the same Firebase project (`new-portal-666a3`) and
the same role model as the mobile app. It does not replace the app; it gives
admins and instructors a wide screen for the things that are painful on a phone.

## What works today

- **Auth wiring**: email/password sign-in through Firebase Authentication, the
  same accounts as the mobile app. No second login system.
- **Role-based routing**: after sign-in the dashboard reads `users/{uid}` -
  `{ role, profileId }` - and builds the tabs from the role. Admin sees Students
  and Approvals; an instructor sees their own courses; a student sees their
  published results. Firestore rules enforce the same thing, so hiding a tab is
  convenience, not security.
- **Overview**: live counts from `students`, `instructors`, `courses`,
  `courseRegistrations`, plus the number of results waiting for approval.
- **Courses**: the whole catalogue; an instructor sees only the courses where
  `courses.instructorId` is their id.
- **Students** (admin): search by name or email over the `students` collection.
- **Approvals** (admin): `studentResults` where `isPublished == false`, with a
  **Publish** button - the same action as approving in the mobile app (sets
  `isPublished`, `publishedAt`, `updatedAt`), behind a confirmation dialog.
- **Announcements** (staff): the announcement feed plus **New announcement**,
  writing the same document shape the app reads (title, content, category,
  date, isUrgent).
- **My records** (student): published results, read through `studentUid`.

## Before it runs

The dashboard needs its own Firebase **Web** app registration - the Android one
is not usable for web because its API key is restricted to the Android package.

1. Firebase console -> Project settings -> Your apps -> Add app -> Web.
2. Copy the web config into `lib/firebase_options.dart` (`apiKey`, `appId`,
   `authDomain`). Until you do, the app shows a "one step left" screen instead of
   failing silently.

Then:

```bash
cd dashboard
flutter pub get
flutter run -d chrome
```

To publish it:

```bash
flutter build web
firebase deploy --only hosting   # once you add a hosting target for dashboard/
```

## Where this stops

Two write actions exist here (publishing a result, publishing an announcement);
everything else is read-only. Adding students, recording attendance or entering
grades from the dashboard is the next step and needs a decision on which actions
move here, because every one of them also exists in the app and two write paths
for the same record is how data drifts.
