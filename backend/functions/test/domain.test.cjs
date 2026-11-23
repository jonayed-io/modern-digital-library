const { test } = require('node:test');
const assert = require('node:assert/strict');
const { usernameOf, documentId, reactionOf, nextCounts } = require('../lib/domain');

test('normalizes username and rejects reserved, ambiguous and unsafe identifiers', () => {
  assert.equal(usernameOf('  Reader_01 '), 'reader_01');
  for (const input of [null, {}, 'ab', 'a'.repeat(25), 'Admin', '../user', 'a b', 'রিডার', 'a\nuser']) {
    assert.throws(() => usernameOf(input), { code: 'invalid-argument' });
  }
});
test('reaction desired state is idempotent through all transitions', () => {
  for (const previous of [-1, 0, 1]) {
    for (const next of [-1, 0, 1]) {
      const before = { likes: 10 + Number(previous === 1), dislikes: 5 + Number(previous === -1) };
      const after = nextCounts(before.likes, before.dislikes, previous, next);
      assert.deepEqual(after, { likes: 10 + Number(next === 1), dislikes: 5 + Number(next === -1) });
      assert.deepEqual(nextCounts(after.likes, after.dislikes, next, next), after);
    }
  }
});
test('rejects invalid payloads and inconsistent counters', () => {
  for (const value of ['1', 2, {}, null]) assert.throws(() => reactionOf(value));
  for (const id of ['../book', '', 'a/b', null]) assert.throws(() => documentId(id));
  assert.throws(() => nextCounts(0, 0, 1, 0));
  assert.throws(() => nextCounts(-1, 0, 0, 1));
  assert.equal(documentId('book_123'), 'book_123');
});
