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
