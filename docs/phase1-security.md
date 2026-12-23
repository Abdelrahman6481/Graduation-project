# Phase 1 - Security

> **اقرأ ده الأول / Read this first**
> 1. لازم تغيّر المفتاحين المسرّبين (service account + Gemini) من الـ console، لأنهم بقوا في تاريخ الريبو العام ومش كفاية إننا نشيلهم من الملفات.
> 2. شغّل سكريبت الـ migration قبل ما تنزّل النسخة الجديدة، وإلا مفيش حد هيقدر يعمل login.
> 3. الترتيب اللي تحت مهم. متغيّرش الترتيب.

This phase closes the four holes found in the code review: plaintext passwords in
Firestore, a hardcoded admin backdoor, an exposed Gemini API key, and a Firebase
admin service-account key committed to a public repository. It also puts
Firestore rules on real users instead of leaving the database open.

## What changed

| File | Change |
| --- | --- |
| `lib/services/auth_service.dart` | Rewritten. Sign-in is `signInWithEmailAndPassword`; the password is never compared in the app. After sign-in it reads `users/{uid}` for the role and loads the profile from `students/`, `instructors/` or `admins/`. Adds sign-out and password-reset email. |
| `lib/services/account_service.dart` | **New.** Creates Auth accounts for new students / instructors / admins from the admin screens, using a throwaway secondary Firebase app so the admin stays signed in. |
| `lib/pages/auth/login.dart` | Uses `AuthService`. "Forgot Password?" now sends a real Firebase reset email. |
| `lib/pages/auth/instructor_login.dart` | Uses `AuthService`, refuses non-instructor accounts. |
| `lib/models/firestore_models.dart` | `password` removed from `Admin`, `Student`, `Instructor` (and from `toMap`, `fromMap`, `copyWith`). |
| `lib/services/firestore_service.dart` | No function writes a password any more. `updateStudentPhoneAndPassword` -> `updateStudentPhone`. Removed the unused `addNewAdmin`. |
| `lib/pages/admin/admin_home.dart` | Adding a student / instructor / admin now creates the Auth account first, then the profile document. Removed `_addStringIdAdmin`, a hidden admin with a hardcoded password. |
| `lib/pages/student/profile.dart` | Editing the profile updates the phone; a password change now sends a reset email instead of storing a password. |
| `lib/pages/student/visa_payment.dart` | Finds the student by the signed-in user instead of querying `students` by email (that query is no longer allowed). |
| `lib/main.dart` | Removed `createNewAdmin()` (created an admin with `admin123`) and `addSpecificStudent()` (test student with `test123`). |
| `lib/services/chat_service.dart` | Gemini key read from `--dart-define=GEMINI_API_KEY`, no longer in the source. |
| `firestore.rules` | Rewritten: no access without Firebase Auth; writes limited by role; admin records readable only by admins; a student may only change their own phone number. |
| `tool/migrate_to_firebase_auth.js` | **New.** Creates Auth users for the existing Firestore accounts and writes `users/{uid}`; `strip` deletes the plaintext password fields. |
| `tool/create_admin.js` | **New.** Replaces `bin/add_admin.dart`, which wrote a plaintext password. |
| `.gitignore` | Blocks `*firebase-adminsdk*.json`, `service-account*.json`, `.env`, `*.pem`, `*.key`. |
| deleted | `new-portal-666a3-firebase-adminsdk-fbsvc-a30dc2e5d2.json` (the admin service-account key) and `bin/add_admin.dart`. |

The role model, which the app and the rules share:

```
users/{uid} = { role: 'student' | 'instructor' | 'admin', profileId: '<doc id>' }
```

`profileId` is the id the rest of the app already uses (`students/5`, `instructors/12`,
or the uid itself for an admin), so nothing else in the app had to change.

## What you have to do

### 1. Revoke the two leaked credentials

Removing the files does not make them secret again - they are in the git history of
a public repository.

* **Firebase admin key** - Firebase console -> Project settings -> Service accounts.
  Delete the key named `new-portal-666a3-firebase-adminsdk-fbsvc-a30dc2e5d2`, then
  *Generate new private key* and keep that file off the repo.
* **Gemini API key** - https://aistudio.google.com/apikey -> delete the key ending
  in `...BS50gI` (the one that was in `chat_service.dart`) and create a new one.

The Gemini key was also usable by anyone reading the repo, so check the quota/billing
page for that project for anything you did not run.

### 2. Run the migration (before releasing the app)

```bash
npm install firebase-admin
GOOGLE_APPLICATION_CREDENTIALS=/path/to/new-key.json \
  node tool/migrate_to_firebase_auth.js check          # dry run, writes nothing
GOOGLE_APPLICATION_CREDENTIALS=/path/to/new-key.json \
  node tool/migrate_to_firebase_auth.js migrate --apply
```

Every existing student / instructor / admin keeps the same email and the same
password. The script prints any account it had to skip (no email, or a password
shorter than 6 characters - Firebase Auth rejects those, so those few users need a
password reset).

### 3. Build and test the app

```bash
flutter pub get
flutter analyze
flutter build apk --dart-define=GEMINI_API_KEY=<your new key>
```

Log in as a student, an instructor and an admin. Check registration, attendance,
grades and payments.

### 4. Deploy the rules

Only after the new build is installed on the test devices:

```bash
firebase deploy --only firestore:rules
```

Order matters: the old app logs in by reading the `password` field, and the new rules
do not allow that. Old builds stop working the moment the rules go live, so deploy
after the update.

### 5. Remove the plaintext passwords

Once the new version is in everyone's hands:

```bash
GOOGLE_APPLICATION_CREDENTIALS=/path/to/new-key.json \
  node tool/migrate_to_firebase_auth.js strip --apply
```

### 6. Delete the old key from the repository

```bash
git rm new-portal-666a3-firebase-adminsdk-fbsvc-a30dc2e5d2.json
git commit -m "Remove leaked Firebase admin key"
```

The file is still in the git history. The key is worthless once revoked (step 1),
which is why revoking matters more than rewriting history. If you want it gone from
history too, `git filter-repo` or the BFG tool does it - it rewrites every commit,
so coordinate with anyone who has a clone.

## Known limitation (phase 2)

`attendance`, `payments`, `studentResults`, `courseRegistrations`, `submissions` and
`supportTickets` are readable by any signed-in user. The app queries them with
`where('studentId', ==, <numeric id>)`, and rules cannot prove that filter matches the
caller's own id. The fix is to add a `studentUid` field to those documents and query
by it; then each rule can check `resource.data.studentUid == request.auth.uid`. This
is part of the LMS phase, not a regression - today the whole database is open to
anyone with the project id.

## Other notes

* `google-services.json` stays in the repo. It is the normal Firebase client
  configuration, not a secret; it is protected by the package name and the API-key
  restrictions in the Google Cloud console. Make sure the Android API key is limited
  to the app's package name + SHA-1 in Google Cloud -> APIs & Services -> Credentials.
* The Gemini call still runs from the phone, so the key ships inside the app. If you
  want it truly hidden, move that one call to a Cloud Function in phase 2 and keep
  the key on the server.
