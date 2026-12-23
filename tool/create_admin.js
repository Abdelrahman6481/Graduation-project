#!/usr/bin/env node
/**
 * Creates an admin account: a Firebase Auth user, the admins/ document under
 * that user's uid, and the users/{uid} role document.
 *
 *   GOOGLE_APPLICATION_CREDENTIALS=/path/key.json \
 *   node tool/create_admin.js --email admin@example.com --password 'StrongPass1' \
 *        --name "Admin Name" --phone "01000000000" --address "Cairo"
 *
 * Requires: npm install firebase-admin
 * Never commit the service-account key.
 */

const admin = require('firebase-admin');

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  return i > -1 && process.argv[i + 1] ? process.argv[i + 1] : fallback;
}

const email = String(arg('email', '')).trim();
const password = String(arg('password', ''));
const name = arg('name', 'Admin');
const phone = arg('phone', '');
const address = arg('address', '');

if (!email || password.length < 6) {
  console.error('Usage: node tool/create_admin.js --email <email> --password <min 6 chars> [--name] [--phone] [--address]');
  process.exit(1);
}

admin.initializeApp({ credential: admin.credential.applicationDefault() });
const db = admin.firestore();

(async () => {
  try {
    let user;
    try {
      user = await admin.auth().getUserByEmail(email);
      console.log(`Auth user already exists: ${user.uid}`);
    } catch (e) {
      if (e.code !== 'auth/user-not-found') throw e;
      user = await admin.auth().createUser({ email, password, displayName: name });
      console.log(`Auth user created: ${user.uid}`);
    }

    await db.collection('admins').doc(user.uid).set({
      id: user.uid,
      name,
      email,
      phone,
      address,
      lastLogin: admin.firestore.FieldValue.serverTimestamp(),
    }, { merge: true });

    await db.collection('users').doc(user.uid).set({
      role: 'admin',
      profileId: user.uid,
      name,
      email,
    }, { merge: true });

    console.log(`Admin ready: ${email} (uid ${user.uid})`);
  } catch (e) {
    console.error('Failed:', e.message || e);
    process.exit(1);
  }
})();
