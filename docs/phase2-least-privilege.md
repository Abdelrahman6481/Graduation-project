# Phase 2 - least privilege for student records

> **بالعربي:** كل حاجة بتخص الطالب بقى ليها حقل `studentUid` والقواعد بتتأكد منه، فمبقاش أي
> طالب مسجّل يقدر يقرأ درجات أو مدفوعات غيره. لازم تشغّل الـ backfill الأول، وبعدين تنزّل
> الـ indexes، وبعدين النسخة الجديدة، وبعدها القواعد - بالترتيب ده.

Phase 1 closed the database to anyone not signed in, but it left a gap: the six
collections that belong to a student were readable by any signed-in user,
because the app filtered them by the numeric `studentId` and Firestore rules
cannot prove that a numeric filter belongs to the caller.

This phase gives every one of those documents a `studentUid` field that holds
the owner's Firebase Auth uid, moves the app's queries onto it, and tightens the
rules to `resource.data.studentUid == request.auth.uid`.

## What changed

| Piece | Change |
| --- | --- |
| `lib/services/student_directory.dart` | **New.** `currentUid` for documents a student writes, and `uidFor(studentId)` which reads the `studentUids/{studentId}` index for staff screens that write on a student's behalf. |
| `firestore.rules` | `attendance`, `payments`, `studentResults`, `courseRegistrations`, `submissions`, `grades` and `supportTickets` are now readable only by staff or by the student who owns the document. A student may only create a registration / submission / ticket that carries their own uid, and may only update their own payment's `status`, `amountPaid` and `lastUpdated`. New `studentUids/{studentId}` collection: staff read, admin write. |
| Student queries | `attendance.dart`, `results.dart`, `schedule.dart`, `course_registration.dart`, `support_help_desk.dart` and the matching `FirestoreService` methods now filter on `studentUid`. The service methods take an optional `studentUid:` so staff screens keep their old `studentId` behaviour. |
| Writes | `recordAttendance`, the result and grade documents, course registrations, submissions and support tickets now store `studentUid`. |
| `tool/migrate_to_firebase_auth.js` | New `backfill` command: writes `studentUids/{studentId}` for every student and adds `studentUid` to every existing document in those collections. Dry run by default. |
| `lib/pages/student/chat_ai.dart` | The AI chat log gets the same treatment: it is written with `studentUid` and read through it, so one student can no longer read another's chat history. |
| `firestore.indexes.json` | **New.** The seven composite indexes the new queries need. Deploy with `firebase deploy --only firestore:indexes`. |

## Order of work

1. `GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js backfill`
   (dry run, read the counts), then the same with `--apply`.
2. `firebase deploy --only firestore:indexes` - build the indexes before the app
   starts querying them.
3. Ship the app build.
4. `firebase deploy --only firestore:rules`.

Steps 1 and 2 are safe at any time. Steps 3 and 4 are not: until the backfill has
run, a student's own documents carry no `studentUid` and the new rules hide them.

## Still open after this phase

- `students` is still readable by staff as a whole collection, which is intended
  for the admin screens, but worth revisiting if a student-facing directory ever
  appears.
- The AI chat call needs App Check registration (see `docs/firebase-ai-logic.md`);
  unrelated to these rules, but it lands in the same release.

## Follow-up - rules tightened (24 Dec 2026)

A second review of `firestore.rules` found places where phase 2 checked *who*
owned a document but not *what* the owner could change. Fixed in the rules:

| Collection | Was allowed | Now |
| --- | --- | --- |
| `supportTickets/{id}/responses` | read and create by any signed-in user, on any ticket | read by staff or the student who opened the ticket; a student's reply must carry `isAdmin: false` |
| `supportTickets/{id}` | any field changed by the owner | the owner may only change `hasNewResponse` / `updatedAt`; a new ticket must carry the creator's own uid |
| `submissions` | the owner could rewrite any field, including `score`, `feedback`, `gradedBy` | the owner may change `text`, `fileUrl`, `submittedAt` and only while the submission is not graded; a new submission must be `status: submitted` with no grade fields |
| `payments` | the owner could write any `status` and any `amountPaid` | the owner may only set `status: paid` with a non-negative `amountPaid` |
| `courseRegistrations` | the owner could create a document with any status | the owner's new registration must be `status: active`, so a student cannot fabricate a `completed` course that satisfies a prerequisite check |
| `registrations` (legacy) | read by any signed-in user | staff only - it carries the grade map and nothing reads it any more |

`createPayment` now writes `studentUid` on new payment records (looked up in
`studentUids`), because without it the student's own "mark as paid" update is
denied.

## Course membership (same day)

Published course content used to be readable by any signed-in user, because a
rule cannot follow the `courseRegistrations` query that decides enrolment. It
now checks a document instead:

```
courseMembers/{courseId}/students/{uid}
  uid, courseId, studentId, status, addedAt, addedBy
```

* `firestore.rules` reads a course's `modules`, `materials` and `assignments`
  only for staff, or for a student whose membership document exists, and still
  requires `published == true` for students.
* Every place that creates a registration writes the membership in the same
  batch: student self-registration (`course_registration.dart`), the service
  method `registerStudentForCourse`, and the admin enrol dialog
  (`admin_home.dart`). `lib/services/course_membership.dart` owns the shape.
* `node tool/migrate_to_firebase_auth.js memberships --apply` writes the
  membership for every registration that already exists, reading both
  `courseRegistrations` and the legacy `registrations` collection. Dry run by
  default. Run it before the new rules go live, in the same step as `backfill`.

The write rule lets a student create their own membership, exactly as they can
already create their own registration, so the membership is no stronger than the
registration it mirrors. Closing that needs the Cloud Function below.

### Cloud Storage

`storage.rules` cannot check membership: Storage rules cannot read Firestore.
Reading a course file is therefore still open to any signed-in user who knows
its path. Two workable ways to close it, both needing Cloud Functions:

1. Make the bucket staff-only and hand students files through a Function that
   checks membership and returns a short-lived signed URL. The material document
   stores the Function URL. This keeps the app working as it does today.
2. Keep files out of this bucket (Drive links in the material document) and use
   the bucket for staff uploads only.

## Still open

1. **A student can still declare their own payment paid.** The payment screen is
   a simulation. Rules can restrict the fields but cannot verify that money
   arrived. Needs either a real payment provider or a Cloud Function, or a
   `pending` status confirmed by an admin.
2. **Registration checks (prerequisites, GPA course limit, payment status) live
   in the app.** They are queries, and rules cannot evaluate queries. Verifying
   them needs a Cloud Function (`courseRegistrations` created through a callable
   that runs the checks), which would also write the membership, closing the
   self-enrolment gap above.
3. **Course files in Storage** - see above.

Rules cannot be exercised from a checkout; deploy them with
`firebase deploy --only firestore:rules` after the backfill and the new app
build, per the order above.
