#!/usr/bin/env node
/**
 * Migrasi akun lama di Firestore `users/{docId}` ke Firebase Authentication.
 *
 * Aturan:
 *   - UID Firebase Auth = doc.id lama (agar carts/kyc/stores/orders tetap nyambung)
 *   - Email = field `email` bila sudah ada, jika tidak: `<usernameLower>@mypeken.local`
 *   - Password plaintext lama dipindahkan ke Firebase Auth (di-hash oleh Firebase),
 *     lalu field `password` dihapus dari Firestore
 *   - Field lain (isSeller, phone, status, suspend*, createdAt, dll.) TIDAK diubah
 *
 * Cara pakai (dari folder tools/):
 *   1. Taruh service-account.json di folder ini, atau set
 *      $env:GOOGLE_APPLICATION_CREDENTIALS = "path\ke\service-account.json"
 *   2. npm install
 *   3. npm run migrate:dry   -> lihat rencana tanpa mengubah data
 *   4. npm run migrate       -> jalankan migrasi
 *
 * JANGAN commit service-account.json ke git; hapus setelah migrasi selesai.
 */

const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

const PROJECT_ID = 'mypeken-tubes';
const EMAIL_DOMAIN = 'mypeken.local';
const DRY_RUN = process.argv.includes('--dry-run');

function loadCredential() {
  const envPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
  const defaultPath = path.join(__dirname, 'service-account.json');
  const file = envPath ? path.resolve(envPath) : defaultPath;

  if (fs.existsSync(file)) {
    const json = JSON.parse(fs.readFileSync(file, 'utf8'));
    if (json.project_id && json.project_id !== PROJECT_ID) {
      throw new Error(
        `Service account untuk project "${json.project_id}", bukan "${PROJECT_ID}". ` +
          'Unduh kunci dari project mypeken-tubes.',
      );
    }
    console.log(`Menggunakan service account: ${file}`);
    return admin.credential.cert(json);
  }

  console.log(
    `File service account tidak ditemukan (${file}). ` +
      'Mencoba Application Default Credentials...',
  );
  return admin.credential.applicationDefault();
}

async function getAuthUserByUid(uid) {
  try {
    return await admin.auth().getUser(uid);
  } catch (e) {
    if (e.code === 'auth/user-not-found') return null;
    throw e;
  }
}

async function getAuthUserByEmail(email) {
  try {
    return await admin.auth().getUserByEmail(email);
  } catch (e) {
    if (e.code === 'auth/user-not-found') return null;
    throw e;
  }
}

async function main() {
  admin.initializeApp({
    credential: loadCredential(),
    projectId: PROJECT_ID,
  });

  const db = admin.firestore();
  const snap = await db.collection('users').get();
  console.log(`\nDitemukan ${snap.size} dokumen di koleksi users.`);
  console.log(`Mode: ${DRY_RUN ? 'DRY-RUN (tidak mengubah data)' : 'MIGRASI (menulis perubahan)'}\n`);

  let ok = 0;
  let skipped = 0;
  let failed = 0;

  for (const doc of snap.docs) {
    const uid = doc.id;
    const data = doc.data() || {};
    const username = String(data.username || '').trim();

    let email = String(data.email || '').trim().toLowerCase();
    if (!email) {
      const local = username.toLowerCase().replace(/[^a-z0-9._-]/g, '');
      if (!local) {
        console.log(`[SKIP] ${uid}: tidak ada email dan username kosong/non-alfanumerik.`);
        skipped++;
        continue;
      }
      email = `${local}@${EMAIL_DOMAIN}`;
    }

    const oldPassword = typeof data.password === 'string' ? data.password : '';
    const authByUid = await getAuthUserByUid(uid);
    const authByEmail = await getAuthUserByEmail(email);

    if (authByEmail && authByEmail.uid !== uid) {
      console.log(
        `[ERROR] ${uid}: email ${email} sudah dipakai UID lain (${authByEmail.uid}). Tidak diubah.`,
      );
      failed++;
      continue;
    }

    const updates = {};
    if (String(data.email || '') !== email) updates.email = email;
    if (data.provider !== 'password') updates.provider = 'password';
    if (!('photoUrl' in data)) updates.photoUrl = '';
    if (!data.usernameLower && username) updates.usernameLower = username.toLowerCase();
    if ('password' in data) updates.password = admin.firestore.FieldValue.delete();

    const willCreateAuth = !authByUid && !authByEmail;
    const willMovePassword = willCreateAuth && oldPassword.length >= 6;
    const updateKeys = Object.keys(updates);

    if (DRY_RUN) {
      console.log(
        `[DRY] ${uid} | ${username || '-'} -> ${email} | ` +
          `Auth: ${willCreateAuth ? 'buat baru' : 'sudah ada'} | ` +
          `Password: ${willMovePassword ? 'pindah ke Auth' : oldPassword ? 'terlalu pendek / Auth sudah ada' : 'tidak ada'} | ` +
          `Firestore update: ${updateKeys.join(', ') || '-'}`,
      );
      ok++;
      continue;
    }

    try {
      if (willCreateAuth) {
        const payload = {
          uid,
          email,
          disabled: false,
          ...(username ? { displayName: username } : {}),
        };
        if (oldPassword.length >= 6) {
          payload.password = oldPassword;
        } else if (oldPassword.length > 0) {
          console.log(
            `[WARN] ${uid}: password lama < 6 karakter; Auth dibuat tanpa password. ` +
              'Tambahkan password lewat menu "Tambahkan Password" di tab Akun.',
          );
        }
        await admin.auth().createUser(payload);
      }

      if (updateKeys.length > 0) {
        await doc.ref.update(updates);
      }

      console.log(
        `[OK] ${uid} -> ${email}` +
          (willMovePassword ? ' (password dipindah, field password dihapus)' : ''),
      );
      ok++;
    } catch (e) {
      console.log(`[ERROR] ${uid}: ${e.code || ''} ${e.message}`);
      failed++;
    }
  }

  if (!DRY_RUN) {
    const check = await db.collection('users').get();
    const leftover = check.docs.filter((d) => 'password' in (d.data() || {}));
    console.log(`\nCek akhir: ${leftover.length} dokumen masih memiliki field plaintext 'password'.`);
    if (leftover.length > 0) {
      for (const d of leftover) console.log(`  - ${d.id}`);
    }
  }

  console.log(`\nSelesai. OK: ${ok} | SKIP: ${skipped} | ERROR: ${failed}`);
  if (failed > 0) process.exitCode = 1;
}

main().catch((e) => {
  console.error('\nGagal menjalankan migrasi:', e.message);
  if (!process.env.GOOGLE_APPLICATION_CREDENTIALS && !fs.existsSync(path.join(__dirname, 'service-account.json'))) {
    console.error(
      'Pastikan service-account.json ada di folder tools/, atau set $env:GOOGLE_APPLICATION_CREDENTIALS.',
    );
  }
  process.exitCode = 1;
});
