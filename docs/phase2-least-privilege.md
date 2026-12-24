## Course membership and the approval flow (same day)

Published course content used to be readable by any signed-in user, because a
rule cannot follow the `courseRegistrations` query that decides enrolment. It
now checks a document instead:

```
courseMembers/{courseId}/students/{uid}
  uid, courseId, studentId, status, addedAt, addedBy
```

The whole flow, with no Cloud Functions and no billing:

| Step | Who | What is written |
| --- | --- | --- |
| Pay the fees | student | `payments/{studentId}`: `status: pending`, `amountPaid` as claimed |
| Confirm the payment | admin, Finance tab, "Confirm payment" | `status: paid` |
| Register for a course | student, after the payment is confirmed | `courseRegistrations/...`: `status: pending` |
| Approve the registration | admin, Registrations tab, "Approve" | `status: active` **and** the membership document, in one batch |
| Read the course content | student | allowed only while the membership document exists |

* `firestore.rules` gives a course's `modules`, `materials` and `assignments` to
  staff, or to a student whose membership document exists, and still requires
  `published == true` for students.
* A student cannot write a membership and cannot set a registration `active` or a
  payment `paid`. Rules enforce that, not just the screens.
* `lib/services/course_membership.dart` owns the document shape. The admin
  registrations screen (`admin_registrations.dart`) and the admin enrol dialog
  (`admin_home.dart`) are the only writers.
* `node tool/migrate_to_firebase_auth.js memberships --apply` writes the
  membership for every registration that already exists, reading both
  `courseRegistrations` and the legacy `registrations` collection. Dry run by
  default. Run it before the new rules go live, in the same step as `backfill`.

Prerequisites and the GPA course limit are still checked in the student's app
before it writes a `pending` registration. A crafted request can skip those
checks, but the registration then waits for a person to approve it, so the
approval is the real gate.

### Cloud Storage

Course materials are links now: a Drive link or any other URL, stored on the
material document and gated by Firestore membership. `storage.rules` makes the
bucket staff-only, because Storage rules cannot read Firestore and therefore
cannot check membership; anything served from there would be downloadable by any
signed-in user who knows the path.

Consequence to keep in mind: a material document that still points at a file in
the bucket stops working for students. Re-add it as a Drive link.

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

## Still open

1. **Prerequisites and the GPA limit are enforced by approval, not by code.** The
   admin sees only the student id and course id on a pending request; showing the
   student's GPA and completed courses there would make approving a one-second
   decision. Small follow-up, no billing.
2. **Payments are confirmed by a person.** That is the no-cost answer and it is
   deliberate: nothing checks that the money actually arrived. A real provider
   (or a Cloud Function) would replace the confirmation step.
3. **Course files:** any material that still points into the bucket needs
   re-adding as a link.

Rules cannot be exercised from a checkout; deploy them with
`firebase deploy --only firestore:rules` and `firebase deploy --only storage`
after the backfill and the new app build, per the order above.
