# Notifications centre and bulk student import

Two additions that need no billing: no Cloud Functions, no FCM, no extra
services. Both are plain Firestore writes plus app and dashboard screens.

## 1. Notifications centre

### The document

One document per recipient per event, in `notifications/{notificationId}`:

```
notifications/{type}_{referenceId}_{recipientUid}
  recipientUid  string     the Firebase Auth uid that sees it
  type          string     result_published | announcement |
                           assignment_created | assignment_graded
  title         string     list heading
  body          string     one-line detail
  read          bool       false until the recipient opens it
  readAt        timestamp  set when it is marked read
  createdAt     timestamp  server time
  linkKind      string?    course | assignment | announcement | result
  linkId        string?    id of the thing it is about
```

The document id is derived from the event and the recipient, so the same event
can never produce two notifications for the same person. Publishing the same
result again updates that one document (and marks it unread again) instead of
adding a second entry.

### Who writes what

| Event | Where the hook is | Who gets it |
| --- | --- | --- |
| A result is published | `lib/services/firestore_service.dart` (`publishStudentResults`), `lib/pages/admin/admin_results_approval.dart`, `dashboard/lib/pages/approvals_page.dart` | the student whose result it is |
| An announcement is posted | `lib/pages/admin/admin_home.dart`, `dashboard/lib/pages/announcements_page.dart` | every student |
| An assignment is published | `lib/services/assignment_service.dart` (`createAssignment`, only when `published`) | students with an active registration in the course |
| A submission is graded | `lib/services/assignment_service.dart` (`grade`) | the student who submitted |

Every hook goes through `quietly(...)`: a notification that fails is printed in
debug and swallowed, because the action it describes has already happened.

Recipients are resolved from data the app already has:

- course roster: `courseRegistrations` with `status == 'active'`, using
  `studentUid`, and falling back to `studentUids/{studentId}` when a
  registration predates the migration;
- everyone: `studentUids` (the id -> uid index).

A student with no `studentUids` entry is skipped. That only affects accounts
created before the migration script ran, or before the admin's "Add Student"
form started writing the index (it does now: `StudentDirectory.writeIndex`, the
same document shape the import and the migration script write).

### Reading it

- `lib/services/notification_service.dart` - `unreadCountStream(uid)` for the
  badge, `streamForUser(uid)` for the list, `markRead`, `markAllRead`.
- `lib/widgets/notification_bell.dart` - the bell in the app bar, with a live
  unread count. It sits in the student, instructor and admin home screens.
- `lib/pages/notifications_page.dart` - the list. Opening an entry marks it
  read; "Mark all read" clears the badge.

### Rules and indexes

`firestore.rules`:

```
match /notifications/{notificationId} {
  allow get, list: if isSignedIn() &&
    resource.data.recipientUid == request.auth.uid;
  allow create: if isStaff() &&
    request.resource.data.recipientUid is string &&
    request.resource.data.read == false;
  allow update: if isSignedIn() &&
    resource.data.recipientUid == request.auth.uid &&
    request.resource.data.diff(resource.data).affectedKeys()
      .hasOnly(['read', 'readAt']);
  allow delete: if isSignedIn() &&
    resource.data.recipientUid == request.auth.uid;
}
```

Staff create, the recipient reads and marks their own. Nobody can read somebody
else's notification, and a recipient cannot rewrite its text.

`firestore.indexes.json` gains two composite indexes: `(recipientUid, createdAt)`
for the list and `(recipientUid, read)` for the unread count, plus
`(courseId, status)` on `courseRegistrations` for the roster lookup.

### Known limits

- Notifications are written by whichever client triggered the event. If that
  client loses the network after the main write, the notification is missing;
  nothing retries it, because there is no server-side worker.
- Instructors and admins do not get announcement notifications: their
  `profileId` has no uid index the way students do. Extending it means writing
  `users` lookups, which the rules currently allow for admins only.
- There is no read-receipts or per-category mute.

## 2. Bulk student import (dashboard)

`Import students` tab, admin only. Three steps, and nothing is written before
the third.

1. **Choose a file** - CSV, TSV or Excel (`.xlsx`/`.xls`). The first row is the
   header. `dashboard/lib/student_import.dart` parses it (quotes, escaped
   quotes, CRLF, BOM, delimiter detection) and maps the headers onto the student
   fields, accepting the usual spellings: `Student ID`, `Full Name`,
   `Email Address`, `Year`, `Credit Hours`, `Faculty`, `Department`, `GPA`.
2. **Preview** - every row is classified as ready, invalid, duplicate in the
   file, or already in Firestore, with the reason shown next to it. Rows with
   problems are skipped; the counts are shown before anything is created.
3. **Create** - one row at a time, with progress. Each row writes:
   - a Firebase Auth account and `users/{uid}` (`role: student`,
     `profileId: <student id>`) through a throwaway secondary Firebase app, so
     the admin stays signed in;
   - `students/{id}` - the profile the app reads;
   - `studentUids/{id}` - the id -> uid index the app uses to attach attendance,
     results and notifications to the right account.

### Validation rules

The same rules the app's "Add Student" form enforces: numeric id, name, valid
email, level 1-4, credits (whole number, not negative), college, major, GPA
0-4. Phone and address are optional columns, because a registration sheet
rarely has them and they can be filled in later; when a phone is present it has
to look like a phone number. Duplicate ids and emails are caught twice: against
the file itself, and against what Firestore already holds.

### Passwords

There is no email sending in this project, so the import cannot invite students
by mail. Instead:

- by default each account gets its own random 12-character password, shown once
  in the results screen with a "Copy credentials as CSV" button;
- the admin can choose one shared password instead (at least 6 characters).

Either way the passwords are displayed exactly once. A student who loses theirs
uses "forgot password" in the app.

### Known limits

- Excel support reads the first sheet only.
- An account that is created but whose profile write fails is reported with its
  uid so it can be fixed by hand; the import does not delete the account.
- The import creates students only. Instructors and admins still go through the
  app's forms. Those two forms have no id -> uid index of their own: an admin's
  profile id *is* their uid, and nothing in the app or the rules reads an
  instructor id -> uid mapping, so there is nothing to write yet. If instructor
  notifications are added later, `instructorUids/{id}` is the missing piece.

## Deploying

```
firebase deploy --only firestore:rules,firestore:indexes
```

The rules must be deployed before the app writes notifications; without them
every notification write is refused. The indexes build in the background, and a
query that needs one fails until it is ready.

## Tests

- `test/app_notification_test.dart` - document ids, the stored shape, reading a
  document back, and the relative time labels.
- `dashboard/test/student_import_test.dart` - CSV parsing, header mapping,
  validation, duplicates and the credentials CSV.
- `dashboard/test/import_students_page_test.dart` - the page lays out at laptop
  width and refuses to create anything before a file is read.
