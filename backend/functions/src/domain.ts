import { HttpsError } from 'firebase-functions/v2/https';

export function usernameOf(input: unknown): string {
  if (typeof input !== 'string') throw new HttpsError('invalid-argument', 'Username required.');
  const name = input.trim().toLowerCase();
  if (!/^[a-z0-9_]{3,24}$/.test(name) || ['admin', 'administrator', 'support', 'system'].includes(name)) {
    throw new HttpsError('invalid-argument', 'Use 3–24 letters, numbers or underscores.');
  }
  return name;
}

export function documentId(input: unknown): string {
  if (typeof input !== 'string' || !/^[a-zA-Z0-9_-]{1,128}$/.test(input)) {
    throw new HttpsError('invalid-argument', 'Invalid book identifier.');
  }
  return input;
}

export type Reaction = -1 | 0 | 1;
export function reactionOf(input: unknown): Reaction {
  if (input !== -1 && input !== 0 && input !== 1) throw new HttpsError('invalid-argument', 'Invalid reaction.');
  return input;
}

export function nextCounts(likes: number, dislikes: number, previous: Reaction, next: Reaction) {
  if (![likes, dislikes].every(n => Number.isSafeInteger(n) && n >= 0)) {
    throw new HttpsError('failed-precondition', 'Reaction totals need repair.');
  }
  const result = {
    likes: likes - Number(previous === 1) + Number(next === 1),
    dislikes: dislikes - Number(previous === -1) + Number(next === -1),
  };
  if (result.likes < 0 || result.dislikes < 0) throw new HttpsError('failed-precondition', 'Reaction totals need repair.');
  return result;
}
