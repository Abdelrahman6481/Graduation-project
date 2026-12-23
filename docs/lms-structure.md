# LMS structure - derived from what the app already has

> **بالعربي:** الجزء الأول ده موجود فعلاً في التطبيق. الجزء التاني اقتراحي إزاي نكمله
> ليكون LMS كامل، ومحتاج موافقتك قبل ما أكتب كود، عشان الشكل ده هو اللي هيتعامل معاه
> الطلبة والدكاترة.

The app is already a course-management system: courses, registrations,
attendance, grades, results and announcements all exist and are used. An LMS adds
**content delivery** and a **submission lifecycle** on top of that. This note maps
what exists, and proposes the smallest set of additions that makes the app an LMS
without duplicating what is already there.

## 1. What already exists (read from the code, not proposed)

| Collection | Shape today | Role in an LMS |
| --- | --- | --- |
| `courses/{id}` | `code`, `name`, `credits`, `instructor`, `instructorId`, `description`, `isActive` | The course itself |
| `courseRegistrations/{id}` | `studentId`, `studentUid`, `courseId`, `sectionId`, `status`, `registrationDate` | Enrolment - the source of truth for "who is in this course" |
| `attendance/{id}` | `studentId`, `studentUid`, `courseId`, `date`, `isPresent`, `notes` | Attendance per session |
| `assignments/{id}` | assignment records used by the instructor screens | Tasks, but without a due date or a points model in every case |
| `submissions/{id}` | `studentId`, `studentUid`, assignment/course reference | Student work, without a grade or feedback field |
| `studentResults/{id}` | `studentId`, `studentUid`, `courseId`, `midtermGrade`, `finalGrade`, `assignmentsGrade`, `totalGrade`, `letterGrade`, `isPublished`, `instructorId` | The gradebook row per student per course |
| `grades/{id}` | instructor-entered grades with `status: pending/approved` | The approval workflow in front of `studentResults` |
| `announcements/{id}` | title, content, category | Course and system news |
| `examSchedules/{id}` | exam entries per course | Exam calendar |
| `chatHistory/{id}` | `studentId`, `studentUid`, `text`, `isUser`, `timestamp` | The AI study assistant |

So the backbone of an LMS - **course, enrolment, session, assessment, grade** -
is already there and already secured. What is missing is the *content* axis
(materials, lessons) and the *assignment lifecycle* (due dates, grading,
feedback, resubmission).

## 2. Proposed additions (these are my choices - please approve before code)

All of it is additive: new fields on existing documents and two new
subcollections. Nothing is renamed, nothing is migrated, and the app keeps
working while it is built.

### 2.1 Course content

```
courses/{courseId}
  syllabus: string            // short course description for the syllabus view
  updatedAt: timestamp

courses/{courseId}/modules/{moduleId}
  title: string
  order: number               // display order
  published: boolean          // students see only published modules
  createdAt, createdBy

courses/{courseId}/materials/{materialId}
  moduleId: string            // which module it belongs to
  title: string
  type: 'file' | 'link' | 'video'
  url: string                 // Firebase Storage path or external URL
  published: boolean
  createdAt, createdBy
```

Why a subcollection: material belongs to exactly one course and is read with the
course. Storage paths stay under `courses/{courseId}/...` so the Storage rules can
mirror the Firestore ones.

### 2.2 Assignment lifecycle (extend what exists)

```
assignments/{id}
  + courseId, moduleId
  + dueAt: timestamp
  + maxPoints: number
  + published: boolean

submissions/{id}
  + grade: number | null
  + feedback: string | null
  + gradedAt, gradedBy
  + attachments: string[]     // Storage paths
  + status: 'submitted' | 'graded' | 'returned'
```

The gradebook then stays where it already is: `studentResults` keeps the course
total, and `submissions` keeps the per-assignment detail. `assignmentsGrade` in
`studentResults` becomes a computed value instead of a typed one.

### 2.3 Course announcements

`announcements/{id}` today is a general feed. Add `courseId: string | null`:
`null` means the whole faculty, a value means that course's students. Nothing else
changes, and the existing announcements keep working as faculty-wide.

### 2.4 Deliberately not proposed yet

- **Quizzes / question banks** - a real feature with its own model, worth its own
  phase.
- **Discussion forums** - high moderation cost, low value for a faculty app.
- **Live sessions** - needs an external provider decision.

## 3. Rules sketch for the new pieces

```
match /courses/{courseId}/modules/{moduleId} {
  allow read: if isSignedIn() &&
    (isStaff() || (resource.data.published == true && enrolledIn(courseId)));
  allow write: if isStaff();
}
match /courses/{courseId}/materials/{materialId} {
  allow read: if isSignedIn() &&
    (isStaff() || (resource.data.published == true && enrolledIn(courseId)));
  allow write: if isStaff();
}
```

`enrolledIn(courseId)` is a `get()` on a registration document, which needs a
deterministic id. Two options:

1. **Deterministic registration id** `"{studentId}_{courseId}"` - one `exists()`
   call in rules, cheapest. Requires the app to write registrations with that id
   (the code already builds ids this way for attendance).
2. **A `courseMembers/{courseId}/students/{uid}` mirror** written when a
   registration is created - one document per enrolment, also one `get()`.

I would take option 1: it needs no new collection and the id pattern is already
used elsewhere in the app.

## 4. What this does not change

- No migration: existing documents stay valid, the new fields are optional.
- No change to the auth model: `users/{uid}` keeps deciding the role.
- No change to the gradebook maths until the assignment grading is in place.

## 5. What I need from you

A yes/no on the shape above - specifically: modules + materials as subcollections,
the assignment fields, `courseId` on announcements, and the deterministic
registration id. With that, the build order is: course content (modules +
materials + Storage rules), then the assignment lifecycle, then the dashboard
screens that read them.
