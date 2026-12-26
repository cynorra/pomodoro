// Security rules for the cafe chat.
const { test, before, after, beforeEach, describe } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const {
  serverTimestamp, doc, setDoc, deleteDoc, getDocs, collection, query, orderBy, limit, writeBatch, Timestamp,
} = require('firebase/firestore');

let env;

before(async () => {
  const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST || '127.0.0.1:8080').split(':');
  env = await initializeTestEnvironment({
    projectId: 'demo-studycafe-chat',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
      host,
      port: Number(port),
    },
  });
});

after(async () => { await env.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); });

const as = (uid) => env.authenticatedContext(uid).firestore();

function send(db, uid, id, extra = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, 'chat', id), { uid, name: 'Mia', text: 'merhaba', createdAt: serverTimestamp(), ...extra });
  batch.set(doc(db, 'chat_throttle', uid), { lastAt: serverTimestamp(), lastId: id });
  return batch.commit();
}

describe('cafe chat', () => {
  test('a signed-in user can post and read', async () => {
    await assertSucceeds(send(as('a'), 'a', 'm1'));
    await assertSucceeds(getDocs(query(collection(as('b'), 'chat'), orderBy('createdAt', 'desc'), limit(50))));
  });

  test('a second message inside the cooldown is refused', async () => {
    await assertSucceeds(send(as('a'), 'a', 'm1'));
    await assertFails(send(as('a'), 'a', 'm2'));
  });

  test('a message without the throttle write is refused', async () => {
    await assertFails(setDoc(doc(as('a'), 'chat', 'm1'), { uid: 'a', name: 'Mia', text: 'x', createdAt: serverTimestamp() }));
  });

  test('two messages cannot share one throttle write', async () => {
    const db = as('a');
    const batch = writeBatch(db);
    for (const id of ['m1', 'm2']) {
      batch.set(doc(db, 'chat', id), { uid: 'a', name: 'Mia', text: 'x', createdAt: serverTimestamp() });
    }
    batch.set(doc(db, 'chat_throttle', 'a'), { lastAt: serverTimestamp(), lastId: 'm2' });
    await assertFails(batch.commit());
  });

  test('impersonation, swearing and long text are refused', async () => {
    await assertFails(send(as('a'), 'a', 'm1', { uid: 'b' }));
    await assertFails(send(as('a'), 'a', 'm2', { text: 'Siktir git' }));
    await assertFails(send(as('a'), 'a', 'm3', { text: 'x'.repeat(201) }));
  });

  test('only the author deletes a message', async () => {
    await assertSucceeds(send(as('a'), 'a', 'm1'));
    await assertFails(deleteDoc(doc(as('b'), 'chat', 'm1')));
    await assertSucceeds(deleteDoc(doc(as('a'), 'chat', 'm1')));
  });

  test('deleting the throttle does not skip the wait', async () => {
    await assertSucceeds(send(as('a'), 'a', 'm1'));
    await assertFails(deleteDoc(doc(as('a'), 'chat_throttle', 'a')));
  });

  test('a message can be reported with its text', async () => {
    await assertSucceeds(setDoc(doc(as('a'), 'reports', 'a_b'), {
      reportedUid: 'b', reporterUid: 'a', reason: 'inappropriateMessage', message: 'kotu', createdAt: serverTimestamp(),
    }));
  });
});
