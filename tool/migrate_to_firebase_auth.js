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
 *   2. npm install firebase-admin
 *   3. Dry run first (writes nothing):
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js check
 *   4. Apply:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js migrate --apply
 *   5. After the new app version is released:
 *        GOOGLE_APPLICATION_CREDENTIALS=/path/key.json node tool/migrate_to_firebase_auth.js strip --apply
 *
 * Safe to run more than once: accounts that are already linked are skipped.
 */

const admin = require('firebase-admin');

const COLLECTIONS = [
  { name: 'admins', role: 'admin' },
  { name: 'instructors', role: 'instructor' },
  { name: 'students', role: 'student' },
];

const args = process.argv.slice(2);
const command = args[0];
const apply = args.includes('--apply');

if (!['check', 'migrate', 'strip'].includes(command)) {
  console.error('Usage: node tool/migrate_to_firebase_auth.js <check|migrate|strip> [--apply]');
  process.exit(1);
}

admin.initializeApp({ credential: admin.credential.applicationDefault() });
const db = admin.firestore();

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
        existing = await admin.auth().getUserByEmail(email);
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
        }
        report.linked++;
        console.log(`  = ${label} -> existing auth user ${existing.uid}`);
        continue;
      }

      if (apply) {
        const created = await admin.auth().createUser({
          email,
          password,
          displayName: data.name || undefined,
        });
        await db.collection('users').doc(created.uid).set({
          role,
          profileId: doc.id,
          email,
          name: data.name || '',
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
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
        await doc.ref.update({ password: admin.firestore.FieldValue.delete() });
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

(async () => {
  try {
    if (command === 'migrate') await migrate();
    if (command === 'check') await migrate();
    if (command === 'strip') await strip();
  } catch (e) {
    console.error('Failed:', e.message || e);
    process.exit(1);
  }
})();
