#!/usr/bin/env node
/**
 * CIC Hub - move the existing accounts onto Firebase Authentication.
 *
 * What it does
 * ------------
 * The app used to store a plaintext password inside every students/,
 * instructors/ and admins/ document. This script creates a real Firebase Auth
 * user for each of those documents (keeping the same email and the same
 * password, so nobody has to change anything) and writes the role document the
 * app and the security rules read:
 *
 *     users/{uid} = { role, profileId, name, email }
 *
 * `strip` then deletes the plaintext password fields, once the new app build is
 * live. Run `strip` only after the updated app is released.
 *
 * Usage
 * -----
 *   1. Firebase console -> Project settings -> Service accounts ->
 *      "Generate new private key". Save the file OUTSIDE the repo.
 *      Never commit it; .gitignore already blocks *firebase-adminsdk*.json.
 *   2. cd tool && npm install    (installs firebase-admin 14.7.0, pinned in
 *      tool/package.json; use `npm ci` for an exact reinstall)
 *   3. Dry run first (writes nothing):
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js check
 *   4. Apply:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js migrate --apply
 *   5. Before shipping the app build that reads student-owned records:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js backfill --apply
 *      (adds the studentUid field the security rules check, and the
 *      studentUids/{studentId} index the app uses to fill it in)
 *   5b. Also before shipping, once, so students keep access to the courses
 *      they are already registered for:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js memberships --apply
 *      (writes courseMembers/{courseId}/students/{uid} for every existing
 *      registration; the rules check it before handing out course content)
 *   6. After the new app version is released:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js strip --apply
 *
 * Safe to run more than once: accounts that are already linked are skipped.
 */

const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getAuth } = require('firebase-admin/auth');

const COLLECTIONS = [
  { name: 'admins', role: 'admin' },
  { name: 'instructors', role: 'instructor' },
  { name: 'students', role: 'student' },
];

const args = process.argv.slice(2);
const command = args[0];
const apply = args.includes('--apply');

if (!['check', 'migrate', 'strip', 'backfill', 'memberships'].includes(command)) {
  console.error('Usage: node tool/migrate_to_firebase_auth.js <check|migrate|backfill|memberships|strip> [--apply]');
  process.exit(1);
}

// applicationDefault() reads GOOGLE_APPLICATION_CREDENTIALS (a service-account
// key you generated yourself) or the credentials of the machine it runs on.
initializeApp({ credential: applicationDefault() });
const db = getFirestore();
const auth = getAuth();

async function migrate() {
  const report = { linked: 0, created: 0, skipped: [], conflicts: [] };

  for (const { name, role } of COLLECTIONS) {
    const snapshot = await db.collection(name).get();
    console.log(`\n${name}: ${snapshot.size} document(s)`);

    for (const doc of snapshot.docs) {
      const data = doc.data() || {};
      const email = String(data.email || '').trim();
      const password = String(data.password || '');
      const label = `${name}/${doc.id}`;

      if (!email) {
        report.skipped.push(`${label}: no email address`);
        continue;
      }
      if (password.length < 6) {
        report.skipped.push(`${label} (${email}): password missing or shorter than 6 characters`);
        continue;
      }

      let existing = null;
      try {
        existing = await auth.getUserByEmail(email);
      } catch (e) {
        if (e.code !== 'auth/user-not-found') throw e;
      }

      if (existing) {
        const usersDoc = await db.collection('users').doc(existing.uid).get();
        const linked = usersDoc.exists ? usersDoc.data() : null;
        if (linked && String(linked.profileId) !== String(doc.id)) {
          report.conflicts.push(
            `${label}: ${email} is already linked to ${linked.role}/${linked.profileId}`
          );
          continue;
        }
        if (apply) {
          await db.collection('users').doc(existing.uid).set(
            { role, profileId: doc.id, email, name: data.name || '' },
            { merge: true }
          );
          // The role claim is what Cloud Storage rules read (they cannot read
          // Firestore). Tokens pick it up on the next refresh.
          await auth.setCustomUserClaims(existing.uid, { role });
        }
        report.linked++;
        console.log(`  = ${label} -> existing auth user ${existing.uid}`);
        continue;
      }

      if (apply) {
        const created = await auth.createUser({
          email,
          password,
          displayName: data.name || undefined,
        });
        await db.collection('users').doc(created.uid).set({
          role,
          profileId: doc.id,
          email,
          name: data.name || '',
          createdAt: FieldValue.serverTimestamp(),
        });
        await auth.setCustomUserClaims(created.uid, { role });
        report.created++;
        console.log(`  + ${label} -> new auth user ${created.uid}`);
      } else {
        report.created++;
        console.log(`  + ${label} would get an auth user`);
      }
    }
  }

  console.log('\n--- summary ---');
  console.log(`already linked : ${report.linked}`);
  console.log(`new accounts   : ${report.created}`);
  console.log(`skipped        : ${report.skipped.length}`);
  report.skipped.forEach((line) => console.log(`   - ${line}`));
  console.log(`conflicts      : ${report.conflicts.length}`);
  report.conflicts.forEach((line) => console.log(`   ! ${line}`));
  if (!apply) {
    console.log('\nDry run - nothing was written. Re-run with --apply to make the changes.');
  }
}

async function strip() {
  let found = 0;
  let removed = 0;

  for (const { name } of COLLECTIONS) {
    const snapshot = await db.collection(name).get();
    for (const doc of snapshot.docs) {
      const data = doc.data() || {};
      if (!Object.prototype.hasOwnProperty.call(data, 'password')) continue;
      found++;
      if (apply) {
        await doc.ref.update({ password: FieldValue.delete() });
        removed++;
      }
      console.log(`  ${apply ? '-' : '?'} ${name}/${doc.id} ${apply ? 'password field removed' : 'still has a password field'}`);
    }
  }

  console.log('\n--- summary ---');
  console.log(`documents with a password field : ${found}`);
  console.log(`password fields removed         : ${removed}`);
  if (!apply) {
    console.log('\nDry run - nothing was written. Re-run with --apply once the new app is live.');
  }
}

/**
 * Adds `studentUid` to every document that belongs to a student, so the
 * security rules can check ownership directly instead of trusting a client
 * filter on the numeric student id. Also writes studentUids/{studentId}.
 */
async function backfill() {
  const usersSnapshot = await db.collection('users').get();
  const uidByProfileId = new Map();
  const students = [];

  usersSnapshot.forEach((doc) => {
    const data = doc.data() || {};
    if (data.role !== 'student') return;
    const profileId = String(data.profileId || '');
    if (!profileId) return;
    uidByProfileId.set(profileId, doc.id);
    students.push({ studentId: profileId, uid: doc.id, name: data.name || '' });
  });

  console.log(`students with an auth account: ${students.length}`);

  let claims = 0;
  for (const userDoc of usersSnapshot.docs) {
    const data = userDoc.data() || {};
    if (!data.role) continue;
    if (apply) {
      await auth.setCustomUserClaims(userDoc.id, { role: data.role });
    }
    claims++;
  }
  console.log(`role claims ${apply ? 'set' : 'to set'}: ${claims}`);

  let indexed = 0;
  for (const student of students) {
    if (apply) {
      await db.collection('studentUids').doc(student.studentId).set({
        uid: student.uid,
        name: student.name,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    indexed++;
  }
  console.log(`studentUids documents written: ${indexed}`);

  const targets = [
    { collection: 'attendance', idField: 'studentId' },
    { collection: 'payments', idField: 'studentId' },
    { collection: 'studentResults', idField: 'studentId' },
    { collection: 'courseRegistrations', idField: 'studentId' },
    { collection: 'submissions', idField: 'studentId' },
    { collection: 'grades', idField: 'studentId' },
    { collection: 'supportTickets', idField: 'userId' },
  ];

  const report = { updated: 0, alreadyOk: 0, orphaned: [] };

  for (const target of targets) {
    const snapshot = await db.collection(target.collection).get();
    let updated = 0;
    let ok = 0;
    let orphans = 0;

    for (const doc of snapshot.docs) {
      const data = doc.data() || {};
      const rawId = data[target.idField] !== undefined ? data[target.idField] : doc.id;
      const studentId = String(rawId);
      const uid = uidByProfileId.get(studentId);

      if (!uid) {
        orphans++;
        report.orphaned.push(`${target.collection}/${doc.id} (${target.idField}=${studentId})`);
        continue;
      }
      if (data.studentUid === uid) {
        ok++;
        continue;
      }
      if (apply) {
        await doc.ref.update({ studentUid: uid });
      }
      updated++;
    }

    report.updated += updated;
    report.alreadyOk += ok;
    console.log(
      `  ${target.collection}: ${snapshot.size} doc(s) - ${updated} ${apply ? 'updated' : 'to update'}, ${ok} already ok, ${orphans} without a matching student`
    );
  }

  console.log('\n--- summary ---');
  console.log(`studentUids documents : ${indexed}`);
  console.log(`documents updated     : ${report.updated}`);
  console.log(`already correct       : ${report.alreadyOk}`);
  console.log(`no matching student   : ${report.orphaned.length}`);
  report.orphaned.slice(0, 30).forEach((line) => console.log(`   - ${line}`));
  if (!apply) {
    console.log('\nDry run - nothing was written. Re-run with --apply to make the changes.');
  }
}

/**
 * Writes courseMembers/{courseId}/students/{uid} for every registration that
 * already exists, so students keep access to the courses they are enrolled in
 * once the rules start checking membership.
 *
 * Reads both the current `courseRegistrations` collection and the legacy
 * `registrations` one the admin enrol dialog used to write. Safe to run twice:
 * existing membership documents are merged, not duplicated.
 */
async function memberships() {
  const usersSnapshot = await db.collection('users').get();
  const uidByProfileId = new Map();
  usersSnapshot.forEach((doc) => {
    const data = doc.data() || {};
    if (data.role !== 'student') return;
    const profileId = String(data.profileId || '');
    if (profileId) uidByProfileId.set(profileId, doc.id);
  });

  const wanted = new Map();
  let considered = 0;
  let skipped = 0;

  for (const source of ['courseRegistrations', 'registrations']) {
    const snapshot = await db.collection(source).get();
    snapshot.forEach((doc) => {
      const data = doc.data() || {};
      const rawId = data.studentId !== undefined ? data.studentId : doc.id;
      const studentId = String(rawId);
      const courseId = String(data.courseId || '');
      considered++;
      const uid = uidByProfileId.get(studentId);
      if (!uid || !courseId) {
        skipped++;
        return;
      }
      wanted.set(`${courseId}|${uid}`, { courseId, uid, studentId, status: data.status || 'active' });
    });
    console.log(`  ${source}: ${snapshot.size} registration(s)`);
  }

  let written = 0;
  for (const member of wanted.values()) {
    if (apply) {
      await db
        .collection('courseMembers')
        .doc(member.courseId)
        .collection('students')
        .doc(member.uid)
        .set(
          {
            uid: member.uid,
            courseId: member.courseId,
            studentId: member.studentId,
            status: member.status,
            addedAt: FieldValue.serverTimestamp(),
            addedBy: 'backfill',
          },
          { merge: true }
        );
    }
    written++;
  }

  console.log(`registrations read      : ${considered}`);
  console.log(`without a student/uid   : ${skipped}`);
  console.log(`memberships ${apply ? 'written' : 'to write'}    : ${written}`);
  if (!apply) {
    console.log('\nDry run - nothing was written. Re-run with --apply to make the changes.');
  }
}

(async () => {
  try {
    if (command === 'migrate') await migrate();
    if (command === 'check') await migrate();
    if (command === 'strip') await strip();
    if (command === 'backfill') await backfill();
    if (command === 'memberships') await memberships();
  } catch (e) {
    console.error('Failed:', e.message || e);
    process.exit(1);
  }
})();
