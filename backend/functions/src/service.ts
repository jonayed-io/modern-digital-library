import { Firestore, FieldValue } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { documentId, nextCounts, reactionOf, usernameOf } from './domain';

export class LibraryService {
  constructor(private readonly db: Firestore) {}

  async rateLimit(uid: string, action: string, limit: number) {
    const minute = Math.floor(Date.now() / 60000);
    const ref = this.db.doc(`rateLimits/${uid}_${action}_${minute}`);
    await this.db.runTransaction(async tx => {
      const doc = await tx.get(ref);
      const count = doc.exists ? doc.get('count') as number : 0;
      if (count >= limit) throw new HttpsError('resource-exhausted', 'Please wait before trying again.');
      tx.set(ref, { count: count + 1, expiresAt: new Date((minute + 2) * 60000) });
    });
  }

  async availability(input: unknown) {
    const name = usernameOf(input);
    return { username: name, available: !(await this.db.doc(`usernames/${name}`).get()).exists };
  }

  async claimUsername(uid: string, input: unknown) {
    const name = usernameOf(input);
    const claim = this.db.doc(`usernames/${name}`);
    const profile = this.db.doc(`publicProfiles/${uid}`);
    await this.db.runTransaction(async tx => {
      const claimDoc = await tx.get(claim);
      const profileDoc = await tx.get(profile);
      if (claimDoc.exists && claimDoc.get('uid') !== uid) throw new HttpsError('already-exists', 'Username unavailable.');
      if (profileDoc.exists && profileDoc.get('username') !== name) {
        throw new HttpsError('failed-precondition', 'Username changes are not enabled.');
      }
      if (!claimDoc.exists) tx.create(claim, { uid, createdAt: FieldValue.serverTimestamp() });
      if (!profileDoc.exists) tx.create(profile, { username: name, displayName: name, createdAt: FieldValue.serverTimestamp() });
    });
    return { username: name };
  }

  async setBookReaction(uid: string, bookInput: unknown, valueInput: unknown) {
    const bookId = documentId(bookInput);
    const value = reactionOf(valueInput);
    const book = this.db.doc(`books/${bookId}`);
    const reaction = book.collection('reactions').doc(uid);
    return this.db.runTransaction(async tx => {
      const bookDoc = await tx.get(book);
      const old = await tx.get(reaction);
      if (!bookDoc.exists || bookDoc.get('status') !== 'published') throw new HttpsError('not-found', 'Book unavailable.');
      const previous = old.exists ? reactionOf(old.get('value')) : 0;
      const counts = nextCounts(bookDoc.get('likes') ?? 0, bookDoc.get('dislikes') ?? 0, previous, value);
      // Desired-state updates make network retries idempotent (no toggle endpoint).
      if (value === 0) tx.delete(reaction);
      else tx.set(reaction, { value, updatedAt: FieldValue.serverTimestamp() });
      tx.update(book, counts);
      return { value, ...counts };
    });
  }
}
