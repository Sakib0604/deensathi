import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { beforeEach, test } from 'node:test';
import {
  admin, clear, commit, create, del, increment, list, loadRules, read, remove,
  serverTime, set, snapshot, staff, update,
} from './emulator.mjs';

const G = 'groups/g1';
const code = (c) => c.repeat(22);
const CODE = code('A');
const inDays = (n) => new Date(Date.now() + n * 86400e3);
const joined = new Date('2027-01-01T00:00:00Z');

const user = (name, extra = {}) => ({
  displayName: name, provider: 'anonymous', blocked: false, groupIds: [],
  ownedGroupIds: [], syncEnabled: false, ...extra,
});
const claim = (uid, status = 'claimed', at = joined) => ({ uid, status, at });
const group = (extra = {}) => ({
  name: 'Family', ownerUid: 'owner', splitMode: 'choose',
  deadline: inDays(20), maxMembers: 5, status: 'active', round: 1,
  inviteCode: CODE,
  members: {
    owner: { name: 'Owner', joinedAt: joined, invite: CODE },
    bela: { name: 'Bela', joinedAt: joined, invite: CODE },
    chad: { name: 'Chad', joinedAt: joined, invite: CODE },
  },
  juz: {}, doneCount: 0, lastJuz: '', createdAt: joined, ...extra,
});
const flags = (on = true, off = false) => ({
  feature_group_khatm: on, emergency_online_off: off,
});

/** owner, bela and chad are members of g1; dina and evan are not. */
async function seed(groupExtra = {}, flagDoc = flags()) {
  const inGroup = { groupIds: ['g1'] };
  assert.equal(await commit(admin,
    create('config/flags', flagDoc),
    create('users/owner', user('Owner', { ...inGroup, ownedGroupIds: ['g1'] })),
    create('users/bela', user('Bela', inGroup)),
    create('users/chad', user('Chad', inGroup)),
    create('users/dina', user('Dina')),
    create('users/evan', user('Evan', { blocked: true })),
    create(G, group(groupExtra)),
    create(`inviteCodes/${CODE}`, { groupId: 'g1' }),
  ), 'ok');
}
const setAdmin = async (path, changes) =>
  assert.equal(await commit(admin, update(path, changes)), 'ok');
const ok = async (uid, ...w) => assert.equal(await commit(uid, ...w), 'ok');

/** Refusals to check again in the last test. */
const limited = [];
const denied = async (uid, ...w) => {
  const result = await commit(uid, ...w);
  if (result === 'limit') {
    const docs = await snapshot(['config', 'users', 'groups', 'inviteCodes', 'reports']);
    limited.push({ uid, writes: w, docs });
  } else {
    assert.equal(result, 'denied');
  }
};

beforeEach(clear);

// ── Reading ────────────────────────────────────────────────────────────────

test('only members read a group; nobody lists anything', async () => {
  await seed();
  assert.equal((await read('bela', G)).name, 'Family');
  for (const uid of ['dina', null]) assert.equal(await read(uid, G), 'denied');
  for (const list of ['groups', 'inviteCodes', 'users', 'reports']) {
    assert.equal(await read('owner', list), 'denied', list);
  }
});

test('a user document is private', async () => {
  await seed();
  assert.equal((await read('bela', 'users/bela')).displayName, 'Bela');
  assert.equal(await read('chad', 'users/bela'), 'denied');
});

test('an invite code is read by exact code, not by blocked users', async () => {
  await seed();
  const path = `inviteCodes/${CODE}`;
  assert.deepEqual(await read('dina', path), { groupId: 'g1' });
  assert.equal(await read('evan', path), 'denied');
  assert.equal(await read(null, path), 'denied');
});

test('flags, admin and unknown paths are closed', async () => {
  await seed();
  for (const p of ['config/flags', 'admin/audit', 'users/bela/tracker/2027-02'])
    assert.equal(await read('owner', p), 'denied', p);
  await denied('owner', update('config/flags', { feature_group_khatm: true }));
});

// ── Users ──────────────────────────────────────────────────────────────────

test('a user creates only a clean document of their own', async () => {
  await seed();
  await ok('finn', create('users/finn', user('Finn')));
  await denied('gita', create('users/other', user('X')));
  for (const bad of [
    { blocked: true }, { groupIds: ['g1'] }, { ownedGroupIds: ['g1'] },
    { displayName: '' }, { displayName: ' x ' }, { displayName: 'x'.repeat(41) },
    { provider: 'other' }, { email: 'a@example.com' },
  ]) {
    await denied('gita', create('users/gita', user('Gita', bad)));
  }
});

test('users cannot unblock themselves, by edit or by starting again', async () => {
  await seed();
  await denied('evan', update('users/evan', { blocked: false }));
  await denied('evan', update('users/evan', { displayName: 'New' }));
  await denied('evan', del('users/evan'));
  await denied('dina', update('users/dina', { blocked: true }));
});

test('group lists must match the groups', async () => {
  await seed();
  await denied('dina', update('users/dina', { groupIds: ['g1'] }));
  await denied('bela', update('users/bela', { groupIds: [] }));
  await denied('bela', update('users/bela', { ownedGroupIds: ['g1'] }));
  await denied('owner', update('users/owner', { ownedGroupIds: [] }));
  await denied('bela', update('users/bela', { groupIds: ['g1', 'g1'] }));
});

test('an account is deleted only after leaving every group', async () => {
  await seed();
  await denied('bela', del('users/bela'));
  await ok('bela',
    update(G, { 'members.bela': remove }),
    update('users/bela', { groupIds: [] }));
  await ok('bela', del('users/bela'));
  await denied('chad', del('users/dina'));
});

// ── Creating ───────────────────────────────────────────────────────────────

const NEW = code('N');
function creation(uid, name, { g = {}, u = {}, invite = {}, c = NEW } = {}) {
  return [
    create('groups/new', group({
      ownerUid: uid, inviteCode: c, createdAt: serverTime,
      members: { [uid]: { name, joinedAt: serverTime, invite: c } }, ...g,
    })),
    create(`inviteCodes/${c}`, { groupId: 'new', ...invite }),
    update(`users/${uid}`, { groupIds: ['new'], ownedGroupIds: ['new'], ...u }),
  ];
}

test('creating a group writes group, code and user together', async () => {
  await seed();
  await ok('dina', ...creation('dina', 'Dina'));
});

test('each part of a creation is required', async () => {
  await seed();
  const all = creation('dina', 'Dina');
  for (let i = 0; i < 3; i++) await denied('dina', ...all.toSpliced(i, 1));
});

test('a bad new group is refused', async () => {
  await seed();
  for (const g of [
    { ownerUid: 'bela' }, { name: '' }, { name: 'x'.repeat(61) },
    { name: ' x' }, { maxMembers: 31 }, { maxMembers: 1 },
    { splitMode: 'odd' }, { deadline: inDays(-1) }, { deadline: inDays(121) },
    { status: 'completed' }, { round: 2 }, { doneCount: 3 },
    { juz: { 1: claim('dina') } }, { createdAt: joined }, { extra: 1 },
    { members: { dina: { name: 'Fake', joinedAt: serverTime, invite: NEW } } },
    {
      members: {
        dina: { name: 'Dina', joinedAt: serverTime, invite: NEW },
        bela: { name: 'Bela', joinedAt: serverTime, invite: NEW },
      },
    },
  ]) {
    await denied('dina', ...creation('dina', 'Dina', { g }));
  }
  await denied('dina', ...creation('dina', 'Dina', { c: 'short' }));
  await denied('dina', ...creation('dina', 'Dina', { invite: { x: 1 } }));
});

test('blocked, signed-out and unregistered users create nothing', async () => {
  await seed();
  await denied('evan', ...creation('evan', 'Evan'));
  await denied(null, ...creation('dina', 'Dina'));
  await denied('nobody', ...creation('nobody', 'Nobody').slice(0, 2));
});

test('limits: 10 groups joined, 5 owned', async () => {
  await seed();
  const ids = (n) => Array.from({ length: n }, (_, i) => `old${i}`);
  const attempt = (joinedCount, owned) => creation('dina', 'Dina', {
    u: {
      groupIds: [...ids(joinedCount), 'new'],
      ownedGroupIds: [...ids(owned), 'new'],
    },
  });
  await setAdmin('users/dina', { groupIds: ids(10), ownedGroupIds: [] });
  await denied('dina', ...attempt(10, 0));
  await setAdmin('users/dina', { groupIds: ids(5), ownedGroupIds: ids(5) });
  await denied('dina', ...attempt(5, 5));
  await setAdmin('users/dina', { groupIds: ids(9), ownedGroupIds: ids(4) });
  await ok('dina', ...attempt(9, 4));
});

test('switched off (or no flags yet): nothing new, but leaving works', async () => {
  for (const f of [flags(false), flags(true, true), {}]) {
    await clear();
    await seed({}, f);
    await denied('dina', ...creation('dina', 'Dina'));
    await denied('bela', ...take('bela', 7));
    await denied('finn', create('users/finn', user('Finn')));
    await ok('bela',
      update(G, { 'members.bela': remove }),
      update('users/bela', { groupIds: [] }));
    await ok('bela', del('users/bela'));
  }
});

// ── Joining ────────────────────────────────────────────────────────────────

const join = (uid, name, invite = CODE, extra = {}) => [
  update(G, {
    [`members.${uid}`]: { name, joinedAt: serverTime, invite }, ...extra,
  }),
  update(`users/${uid}`, { groupIds: ['g1'] }),
];

test('joining needs the current code, my name and my list', async () => {
  await seed();
  await denied('dina', ...join('dina', 'Dina', code('B')));
  await denied('dina', ...join('dina', 'Someone'));
  await denied('dina', join('dina', 'Dina')[0]);
  await denied('dina', ...join('dina', 'Dina', CODE, { name: 'Mine now' }));
  await denied('evan', ...join('evan', 'Evan'));
  await ok('dina', ...join('dina', 'Dina'));
});

test('nobody is added by someone else', async () => {
  await seed();
  await denied('owner', join('dina', 'Dina')[0]);
});

test('a full or archived group takes no one', async () => {
  await seed({ maxMembers: 3 });
  await denied('dina', ...join('dina', 'Dina'));
  await setAdmin(G, { maxMembers: 5, status: 'archived' });
  await denied('dina', ...join('dina', 'Dina'));
  await setAdmin(G, { status: 'completed' });
  await ok('dina', ...join('dina', 'Dina'));
});

// ── Juz ────────────────────────────────────────────────────────────────────

const setJuz = (uid, n, status, extra = {}) => [update(G, {
  [`juz.${n}`]: { uid, status, at: serverTime }, lastJuz: `${n}`, ...extra,
})];
const take = (uid, n) => setJuz(uid, n, 'claimed');
const finish = (uid, n, extra = {}) =>
  setJuz(uid, n, 'done', { doneCount: increment(1), ...extra });
const release = (n) => [update(G, { [`juz.${n}`]: remove, lastJuz: `${n}` })];

test('claim, finish, undo and release my own juz', async () => {
  await seed();
  await ok('bela', ...take('bela', 7));
  await ok('bela', ...finish('bela', 7));
  assert.equal((await read('bela', G)).doneCount, 1);
  await ok('bela',
    ...setJuz('bela', 7, 'claimed', { doneCount: increment(-1) }));
  await ok('bela', ...release(7));
  assert.deepEqual((await read('bela', G)).juz, {});
});

test('a taken juz is safe from others', async () => {
  await seed({ juz: { 7: claim('bela'), 8: claim('bela', 'done') }, doneCount: 1 });
  await denied('chad', ...take('chad', 7));
  await denied('chad', ...take('chad', 8));
  await denied('chad', ...release(7));
  await denied('chad', ...finish('bela', 7));
  await denied('chad', ...finish('chad', 7));
  await denied('chad', ...setJuz('chad', 8, 'claimed', { doneCount: increment(-1) }));
  await denied('owner', ...release(8));
  await denied('owner', ...take('owner', 8));
  await denied('dina', ...take('dina', 9));
});

test('juz writes must be exact', async () => {
  await seed();
  await denied('bela', ...take('bela', 0));
  await denied('bela', ...take('bela', 31));
  await denied('bela', ...take('chad', 7));
  await denied('bela', ...finish('bela', 7)); // not claimed first
  await denied('bela', ...setJuz('bela', 7, 'claimed', { lastJuz: '8' }));
  await denied('bela', ...setJuz('bela', 7, 'claimed', { doneCount: 5 }));
  await denied('bela', ...setJuz('bela', 7, 'claimed', { 'juz.8': claim('bela') }));
  await denied('bela', ...setJuz('bela', 7, 'claimed', { name: 'Mine' }));
  await denied('bela', update(G, { 'juz.7': claim('bela'), lastJuz: '7' })); // old time
  await denied('bela', update(G, {
    'juz.7': { uid: 'bela', status: 'claimed', at: serverTime, note: 'x' },
    lastJuz: '7',
  }));
  await ok('bela', ...take('bela', 7));
  await denied('bela', ...setJuz('bela', 7, 'done')); // count missing
  await denied('bela', ...finish('bela', 7, { doneCount: increment(2) }));
  await denied('bela', ...finish('bela', 7, { status: 'completed' }));
});

test('two people race for one juz: the first wins', async () => {
  await seed();
  const results = await Promise.all([
    commit('bela', ...take('bela', 3)).catch(() => 'conflict'),
    commit('chad', ...take('chad', 3)).catch(() => 'conflict'),
  ]);
  assert.equal(results.filter((r) => r === 'ok').length, 1);
});

test('an unread juz of someone who left is free', async () => {
  await seed({ juz: { 7: claim('gone'), 8: claim('gone', 'done') }, doneCount: 1 });
  await ok('chad', ...take('chad', 7));
  await denied('chad', ...take('chad', 8));
});

test('the owner reassigns and releases unread juz, never finishes them', async () => {
  await seed({ juz: { 7: claim('bela') } });
  await ok('owner', ...take('chad', 7));
  await ok('owner', ...take('bela', 9));
  await denied('owner', ...take('dina', 7)); // not a member
  await denied('owner', ...finish('chad', 7));
  await ok('owner', ...release(7));
  await denied('bela', ...take('chad', 10));
});

const all = (make) => Object.fromEntries(
  Array.from({ length: 30 }, (_, i) => [i + 1, make(i + 1)]));

test('the 30th juz completes the khatm in the same write', async () => {
  await seed({
    juz: all((n) => claim('bela', n === 30 ? 'claimed' : 'done')), doneCount: 29,
  });
  await denied('bela', ...finish('bela', 30)); // still "active"
  await ok('bela', ...finish('bela', 30, { status: 'completed' }));
  await denied('bela',
    ...setJuz('bela', 30, 'claimed', { doneCount: increment(-1), status: 'active' }));
});

test('nothing changes in an archived group, except leaving', async () => {
  await seed({ status: 'archived', juz: { 7: claim('bela') } });
  await denied('bela', ...take('bela', 8));
  await denied('bela', ...release(7));
  await denied('owner', update(G, { name: 'New' }));
  await ok('bela', update(G, { 'members.bela': remove }));
});

// ── Even split ─────────────────────────────────────────────────────────────

const now = (uid) => ({ uid, status: 'claimed', at: serverTime });

/** The three writes of an even split. */
const thirds = (juz) => [[1, 10], [11, 20], [21, 30]].map(([from, to]) => update(G, {
  ...Object.fromEntries(Object.entries(juz)
    .filter(([n]) => n >= from && n <= to).map(([n, c]) => [`juz.${n}`, c])),
  lastJuz: `${from}-${to}`,
}));

test('the owner shares out all unread juz; read ones stay', async () => {
  const done = claim('bela', 'done');
  await seed({ juz: { 1: done, 2: claim('chad') }, doneCount: 1 });
  const people = ['owner', 'bela', 'chad'];
  const juz = all((n) => (n === 1 ? done : now(people[n % 3])));
  const [first, second, third] = thirds(juz);
  await denied('bela', first);
  for (const bad of [
    { 1: now('chad') }, { 10: now('dina') }, { 10: { ...now('chad'), x: 1 } },
    { 10: { uid: 'chad', status: 'done', at: serverTime } }, { 10: remove },
    { 10: claim('chad') },
  ]) await denied('owner', thirds({ ...juz, ...bad })[0]);
  await denied('owner', update(G, { juz, lastJuz: '1-10' })); // all at once
  await denied('owner',
    update(G, { 'juz.31': now('chad'), lastJuz: '21-30' }));
  await ok('owner', first);
  await ok('owner', second);
  await ok('owner', third);
  const after = (await read('owner', G)).juz;
  assert.equal(Object.keys(after).length, 30);
  assert.equal(after[1].status, 'done');
});

test('the largest group stays within the rule limits', async () => {
  const members = {
    owner: { name: 'Owner', joinedAt: joined, invite: CODE },
    ...Object.fromEntries(Array.from({ length: 29 }, (_, i) =>
      [`m${i}`, { name: `M${i}`, joinedAt: joined, invite: CODE }])),
  };
  const uids = Object.keys(members);
  await seed({ members, maxMembers: 30, juz: all((n) => claim(uids[n % 30])) });
  for (const part of thirds(all((n) => now(uids[(n + 1) % 30])))) {
    await ok('owner', part);
  }
  await ok('owner', update(G, { ownerUid: 'm3' }));
});

// ── Members and owner ──────────────────────────────────────────────────────

test('a member leaves, and changes nothing else on the way', async () => {
  await seed();
  await denied('bela', update(G, { 'members.chad': remove }));
  await denied('bela', update(G, { 'members.bela': remove, name: 'Bye' }));
  await denied('bela', update(G, { 'members.bela': remove, ownerUid: 'chad' }));
  await ok('bela', update(G, { 'members.bela': remove }));
});

test('a blocked member can still leave', async () => {
  await seed();
  await setAdmin('users/bela', { blocked: true });
  await denied('bela', ...take('bela', 7));
  await ok('bela',
    update(G, { 'members.bela': remove }),
    update('users/bela', { groupIds: [] }));
});

test('an owner leaving names the next owner', async () => {
  await seed();
  await denied('owner', update(G, { 'members.owner': remove }));
  await denied('owner', update(G, { 'members.owner': remove, ownerUid: 'dina' }));
  await ok('owner',
    update(G, { 'members.owner': remove, ownerUid: 'bela' }),
    update('users/owner', { groupIds: [], ownedGroupIds: [] }));
  await ok('bela', update(G, { name: 'Now mine' }));
});

test('handing over: owner only, members only', async () => {
  await seed();
  await denied('bela', update(G, { ownerUid: 'bela' }));
  await denied('owner', update(G, { ownerUid: 'dina' }));
  await ok('owner',
    update(G, { ownerUid: 'bela' }),
    update('users/owner', { ownedGroupIds: [] }));
  await denied('owner', update(G, { name: 'Still mine' }));
});

const B = code('B');
const newCode = (extra = {}) => [
  update(G, { inviteCode: B, ...extra }),
  create(`inviteCodes/${B}`, { groupId: 'g1' }),
  del(`inviteCodes/${CODE}`),
];

test('a new invite code replaces the old one', async () => {
  await seed();
  await denied('bela', ...newCode());
  for (let i = 0; i < 3; i++) await denied('owner', ...newCode().toSpliced(i, 1));
  await ok('owner', ...newCode());
  await denied('dina', ...join('dina', 'Dina', CODE));
  await ok('dina', ...join('dina', 'Dina', B));
});

test('removing a member needs a new code, so they stay out', async () => {
  await seed();
  await denied('owner', update(G, { 'members.bela': remove }));
  await denied('bela', ...newCode({ 'members.chad': remove }));
  await denied('owner', ...newCode({
    'members.bela': remove, 'members.chad': remove }));
  await ok('owner', ...newCode({ 'members.bela': remove }));
  await ok('bela', update('users/bela', { groupIds: [] }));
  await denied('bela', ...join('bela', 'Bela', CODE));
});

test('settings: owner only, valid only', async () => {
  await seed();
  await denied('bela', update(G, { name: 'Mine' }));
  for (const bad of [
    { name: '' }, { maxMembers: 2 }, { maxMembers: 31 }, { splitMode: 'x' },
    { deadline: inDays(-1) }, { status: 'completed' }, { doneCount: 30 },
    { round: 9 }, { createdAt: serverTime },
  ]) await denied('owner', update(G, bad));
  await ok('owner', update(G, {
    name: 'আমাদের পরিবার', maxMembers: 3, splitMode: 'even', deadline: inDays(30),
  }));
  // Renaming still works once the deadline has passed.
  await setAdmin(G, { deadline: inDays(-2) });
  await ok('owner', update(G, { name: 'Family' }));
});

test('my name in a group is my display name', async () => {
  await seed();
  await denied('bela', update(G, { 'members.bela.name': 'Fake' }));
  await denied('bela', update(G, { 'members.chad.name': 'Bela' }));
  await denied('bela', update(G, { 'members.bela.joinedAt': inDays(-999) }));
  await ok('bela',
    update('users/bela', { displayName: 'Bela B' }),
    update(G, { 'members.bela.name': 'Bela B' }));
});

test('another round: owner, after completion, from zero', async () => {
  const round = {
    status: 'active', round: 2, juz: {}, doneCount: 0, lastJuz: '',
    deadline: inDays(10),
  };
  await seed({ juz: all(() => claim('bela', 'done')), doneCount: 30 });
  await denied('owner', update(G, round)); // still active
  await setAdmin(G, { status: 'completed' });
  await denied('bela', update(G, round));
  await denied('owner', update(G, { ...round, round: 5 }));
  await denied('owner', update(G, { ...round, doneCount: 1 }));
  await denied('owner', update(G, { ...round, deadline: inDays(-1) }));
  await ok('owner', update(G, round));
});

test('deleting: owner only, together with the code', async () => {
  await seed();
  await denied('bela', del(G), del(`inviteCodes/${CODE}`));
  await denied('owner', del(G));
  await denied('owner', del(`inviteCodes/${CODE}`));
  await ok('owner', del(G), del(`inviteCodes/${CODE}`),
    update('users/owner', { groupIds: [], ownedGroupIds: [] }));
  await ok('bela', update('users/bela', { groupIds: [] }));
});

test('no one hijacks an existing invite code', async () => {
  await seed();
  await denied('dina', update(`inviteCodes/${CODE}`, { groupId: 'new' }));
  await denied('dina', create(`inviteCodes/${B}`, { groupId: 'g1' }));
});

// ── Reports ────────────────────────────────────────────────────────────────

const report = (extra = {}) => ({
  target: { type: 'member', groupId: 'g1', uid: 'chad' }, reason: 'name',
  reporterUid: 'bela', createdAt: serverTime, status: 'open', ...extra,
});

test('members report a member or the group, once each', async () => {
  await seed();
  const id = 'reports/bela_g1_chad';
  await ok('bela', create(id, report()));
  await assert.rejects(commit('bela', create(id, report()))); // exists already
  await denied('bela', update(id, { status: 'closed' }));
  assert.equal(await read('bela', id), 'denied');
  await ok('bela', create('reports/bela_g1_group',
    report({ target: { type: 'group', groupId: 'g1' } })));
});

test('false or malformed reports are refused', async () => {
  await seed();
  const id = 'reports/bela_g1_chad';
  await denied('bela', create('reports/other', report()));
  await denied('chad', create(id, report()));
  await denied('dina', create('reports/dina_g1_chad', report({ reporterUid: 'dina' })));
  for (const bad of [
    { reason: 'a long story' }, { status: 'closed' }, { createdAt: joined },
    { note: 'x' }, { target: { type: 'member', groupId: 'g1', uid: 'dina' } },
  ]) await denied('bela', create(id, report(bad)));
  await denied('bela', create('reports/bela_g1_bela',
    report({ target: { type: 'member', groupId: 'g1', uid: 'bela' } })));
});

// ── Staff ──────────────────────────────────────────────────────────────────

const mod = staff('mod', 'moderator');
const boss = staff('boss', 'owner');
const reviewer = staff('rev', 'reviewer');
const NO_NAME = 'সদস্য';
const NO_GROUP_NAME = 'গ্রুপ খতম';

let entries = 0;
/** The two writes every moderation action carries. */
const audit = (who, action, targetId, extra = {}) => {
  const id = `entry${++entries}`;
  return [
    create(`admin/audit/entries/${id}`, {
      action, targetId, actorUid: who.id, actorRole: who.role, at: serverTime,
      ...extra,
    }),
    set(`admin/staff/marks/${who.id}`, { auditId: id }),
  ];
};
const nameless = [
  update('users/bela', { displayName: NO_NAME }),
  update(G, { 'members.bela.name': NO_NAME }),
];

test('staff read what moderation needs; nobody else does', async () => {
  await seed();
  await ok('bela', create('reports/bela_g1_chad', report()));
  for (const who of [mod, boss]) {
    assert.equal((await read(who, G)).name, 'Family');
    assert.equal((await read(who, 'users/bela')).displayName, 'Bela');
    assert.equal(await read(who, 'groups/gone'), null);
    assert.equal((await read(who, `inviteCodes/${CODE}`)).groupId, 'g1');
    assert.deepEqual(
      await list(who, 'reports', 'status', 'open'), ['bela_g1_chad']);
    assert.deepEqual(await list(who, 'users', 'blocked', true), ['evan']);
    // No browsing: only blocked people, and no list of groups.
    assert.equal(await list(who, 'users'), 'denied');
    assert.equal(await list(who, 'users', 'blocked', false), 'denied');
    assert.equal(await list(who, 'groups'), 'denied');
    assert.equal(await list(who, 'inviteCodes'), 'denied');
  }
  assert.equal(await read(reviewer, `inviteCodes/${CODE}`), 'denied');
  for (const who of [
    reviewer, 'dina', staff('x', 'boss'), staff('x'),
    staff('x', 'owner', 'anonymous'), staff('x', 'moderator', 'password'),
  ]) {
    assert.equal(await read(who, G), 'denied');
    assert.equal(await read(who, 'users/bela'), 'denied');
    assert.equal(await list(who, 'reports', 'status', 'open'), 'denied');
    assert.equal(await list(who, 'users', 'blocked', true), 'denied');
  }
});

test('a moderator resets a name, everywhere, with an audit entry', async () => {
  await seed();
  await denied(mod, ...nameless);
  await denied(reviewer, ...nameless, ...audit(reviewer, 'resetUserName', 'bela'));
  await denied('chad', ...nameless);
  await ok(mod, ...nameless, ...audit(mod, 'resetUserName', 'bela'));
  assert.equal((await read('chad', G)).members.bela.name, NO_NAME);
  // The person may choose a proper name again.
  await ok('bela',
    update('users/bela', { displayName: 'Bela B' }),
    update(G, { 'members.bela.name': 'Bela B' }));
});

test('an audit entry fits one action, one target, one time, one person', async () => {
  await seed();
  for (const entry of [
    audit(mod, 'resetUserName', 'chad'),
    audit(mod, 'unblockUser', 'bela'),
    audit(mod, 'resetUserName', 'bela', { at: joined }),
    audit(mod, 'resetUserName', 'bela', { actorUid: 'boss' }),
    audit(mod, 'resetUserName', 'bela', { actorRole: 'owner' }),
    audit(mod, 'resetUserName', 'bela', { note: 'x' }),
    audit(boss, 'resetUserName', 'bela'),
    audit(mod, 'resetUserName', 'bela').slice(0, 1),
    audit(mod, 'resetUserName', 'bela').slice(1),
  ]) await denied(mod, ...nameless, ...entry);

  await ok(mod, ...nameless, ...audit(mod, 'resetUserName', 'bela'));
  await setAdmin('users/bela', { displayName: 'Bad' });
  // The entry just used covers nothing later.
  await denied(mod, update('users/bela', { displayName: NO_NAME }));
});

test('moderators write neutral names only, and nothing else', async () => {
  await seed();
  const reset = () => audit(mod, 'resetUserName', 'bela');
  await denied(mod, update('users/bela', { displayName: 'Rude' }), ...reset());
  await denied(mod, update(G, { 'members.bela.name': 'Rude' }), ...reset());
  await denied(mod, update(G, { 'members.chad.name': NO_NAME }), ...reset());
  await denied(mod, update(G, { 'members.bela': remove }), ...reset());
  await denied(mod, update('users/bela',
    { displayName: NO_NAME, groupIds: [] }), ...reset());
  const group = () => audit(mod, 'resetGroupName', 'g1');
  await denied(mod, update(G, { name: 'Rude' }), ...group());
  await denied(mod, update(G, { name: NO_GROUP_NAME, ownerUid: 'mod' }), ...group());
  await denied(mod, update(G, { name: NO_GROUP_NAME }));
  await ok(mod, update(G, { name: NO_GROUP_NAME }), ...group());
});

test('blocking takes the name; unblocking only lifts the block', async () => {
  await seed();
  const block = update('users/bela', { blocked: true, displayName: NO_NAME });
  await denied(mod, block);
  await denied(mod, update('users/bela', { blocked: true }),
    ...audit(mod, 'blockUser', 'bela'));
  await ok(mod, block, update(G, { 'members.bela.name': NO_NAME }),
    ...audit(mod, 'blockUser', 'bela'));
  await denied('bela', update('users/bela', { displayName: 'Bela' }));
  await denied(mod, update('users/bela', { blocked: false, displayName: 'B' }),
    ...audit(mod, 'unblockUser', 'bela'));
  await ok(mod, update('users/bela', { blocked: false }),
    ...audit(mod, 'unblockUser', 'bela'));
  await ok('bela', update('users/bela', { displayName: 'Bela' }));
});

test('deleting a reported group takes its code along', async () => {
  await seed();
  const gone = [del(G), del(`inviteCodes/${CODE}`)];
  await denied(mod, ...gone);
  await denied(mod, gone[0], ...audit(mod, 'deleteGroup', 'g1'));
  await denied(mod, gone[1], ...audit(mod, 'deleteGroup', 'g1'));
  await denied(mod, ...gone, ...audit(mod, 'deleteGroup', 'g2'));
  await ok(mod, ...gone, ...audit(mod, 'deleteGroup', 'g1'));
  // Members can still tidy their own lists.
  await ok('bela', update('users/bela', { groupIds: [] }));
});

test('closing the reports about one target', async () => {
  await seed();
  await ok('bela', create('reports/bela_g1_chad', report()));
  await ok('owner', create('reports/owner_g1_chad', report({ reporterUid: 'owner' })));
  await ok('bela', create('reports/bela_g1_group',
    report({ target: { type: 'group', groupId: 'g1' } })));
  const close = (id, status = 'resolved') => update(`reports/${id}`, { status });
  const both = [close('bela_g1_chad'), close('owner_g1_chad')];
  await denied(mod, ...both);
  await denied(mod, ...both, ...audit(mod, 'dismissReports', 'g1_chad'));
  await denied(mod, close('bela_g1_group'), ...audit(mod, 'resolveReports', 'g1_chad'));
  await denied(mod, update('reports/bela_g1_chad', { status: 'resolved', reason: 'spam' }),
    ...audit(mod, 'resolveReports', 'g1_chad'));
  await ok(mod, ...both, ...audit(mod, 'resolveReports', 'g1_chad'));
  await ok(mod, close('bela_g1_group', 'dismissed'),
    ...audit(mod, 'dismissReports', 'g1_group'));
  await denied(mod, close('bela_g1_chad', 'open'), ...audit(mod, 'resolveReports', 'g1_chad'));
});

test('the audit log is for the owner, and never changes', async () => {
  await seed();
  await ok(mod, ...nameless, ...audit(mod, 'resetUserName', 'bela'));
  const id = `admin/audit/entries/entry${entries}`;
  assert.equal((await read(boss, id)).action, 'resetUserName');
  assert.equal((await list(boss, 'admin/audit/entries')).length, 1);
  for (const who of [mod, reviewer, 'bela'])
    assert.equal(await read(who, id), 'denied');
  await denied(boss, update(id, { action: 'blockUser' }));
  await denied(boss, del(id));
  await denied(mod, set('admin/staff/marks/boss', { auditId: 'x' }));
});

test('the largest name reset fits: 10 groups of 30', async () => {
  const members = {};
  for (let i = 0; i < 29; i++)
    members[`m${i}`] = { name: `M${i}`, joinedAt: joined, invite: CODE };
  members.bela = { name: 'Bad', joinedAt: joined, invite: CODE };
  const ids = Array.from({ length: 10 }, (_, i) => `big${i}`);
  await ok(admin, create('config/flags', flags()),
    create('users/bela', user('Bad', { groupIds: ids })),
    ...ids.map((id) => create(`groups/${id}`, group({ members }))));
  await ok(mod, update('users/bela', { blocked: true, displayName: NO_NAME }),
    ...ids.map((id) => update(`groups/${id}`, { 'members.bela.name': NO_NAME })),
    ...audit(mod, 'blockUser', 'bela'));
});

// ── Feature switches ───────────────────────────────────────────────────────

const request = (extra = {}) => set('admin/switches', {
  values: { feature_group_khatm: { android: 20, web: 0 } },
  state: 'queued', byUid: 'boss', at: serverTime, ...extra,
});
const asked = (who = boss, action = 'requestSwitches') =>
  audit(who, action, 'switches');

test('the owner queues and withdraws switches; the job does the rest', async () => {
  await seed();
  await denied(boss, request());
  await denied(mod, request({ byUid: 'mod' }), ...asked(mod));
  for (const bad of [
    { state: 'published' }, { byUid: 'mod' }, { at: joined }, { values: {} },
    { values: 'x' }, { note: 'x' },
  ]) await denied(boss, request(bad), ...asked());
  await ok(boss, request(), ...asked());
  assert.equal((await read(boss, 'admin/switches')).state, 'queued');
  for (const who of [mod, reviewer, 'bela', null])
    assert.equal(await read(who, 'admin/switches'), 'denied');

  const withdraw = update('admin/switches', { state: 'withdrawn' });
  await denied(boss, withdraw);
  await denied(boss, update('admin/switches', { state: 'published' }),
    ...asked(boss, 'withdrawSwitches'));
  await ok(boss, withdraw, ...asked(boss, 'withdrawSwitches'));
  await denied(boss, withdraw, ...asked(boss, 'withdrawSwitches'));
  await ok(boss, request(), ...asked());

  await ok(admin, create('admin/switchesLive', { values: {} }));
  assert.deepEqual(await read(boss, 'admin/switchesLive'), { values: {} });
  assert.equal(await read(mod, 'admin/switchesLive'), 'denied');
  await denied(boss, update('admin/switchesLive', { values: 'x' }));
});

test('the owner stops everything online at once', async () => {
  await seed();
  const online = (off, who = boss) => [
    update('config/flags', { emergency_online_off: off }),
    ...audit(who, off ? 'onlineOff' : 'onlineOn', 'online'),
  ];
  await denied(boss, online(true)[0]);
  await denied(mod, ...online(true, mod));
  await denied(boss, update('config/flags', { emergency_online_off: true }),
    ...audit(boss, 'onlineOn', 'online'));
  await denied(boss, update('config/flags',
    { emergency_online_off: true, feature_group_khatm: false }),
    ...audit(boss, 'onlineOff', 'online'));
  await ok(boss, ...online(true));
  await denied('bela', create('reports/bela_g1_chad', report()));
  await ok(boss, ...online(false));
  await ok('bela', create('reports/bela_g1_chad', report()));
});

// ── Prayer times ───────────────────────────────────────────────────────────

const PT = 'admin/prayerTimes';
const D1 = 'draft-one-0123456789', D2 = 'draft-two-0123456789';
const boss2 = staff('boss2', 'owner');
const drafting = (id = D1, extra = {}, who = boss) => [
  set(PT, {
    values: { offsets: { dhaka: { fajr: -1 } }, ramadanStart: '2027-02-09' },
    draftId: id, state: 'draft', byUid: who.id, at: serverTime, ...extra,
  }),
  ...audit(who, 'draftPrayerTimes', id),
];
const deciding = (who, state, id = D1, extra = {}) => [
  update(PT, { state, reviewedBy: who.id, reviewedAt: serverTime, ...extra }),
  ...audit(who, state === 'approved' ? 'approvePrayerTimes' : 'rejectPrayerTimes', id),
];

test('only the owner drafts prayer times', async () => {
  await denied(boss, drafting()[0]);
  for (const who of [mod, reviewer]) await denied(who, ...drafting(D1, {}, who));
  for (const bad of [
    { state: 'approved' }, { byUid: 'mod' }, { at: joined }, { values: 'x' },
    { values: { offsets: {}, ramadanStart: '', more: 1 } }, { draftId: 'short' },
    { reviewedBy: 'rev' },
  ]) await denied(boss, ...drafting(D1, bad));
  await ok(boss, ...drafting());
  await denied(boss, ...drafting(D1)); // a new draft needs a new id
  await ok(boss, ...drafting(D2));
  for (const who of [boss, reviewer]) assert.equal((await read(who, PT)).state, 'draft');
  for (const who of [mod, 'bela', null]) assert.equal(await read(who, PT), 'denied');
});

test('nobody approves their own draft; a reviewer or second owner does', async () => {
  await ok(boss, ...drafting());
  await denied(boss, ...deciding(boss, 'approved'));
  await denied(boss, ...deciding(boss, 'rejected'));
  await denied(mod, ...deciding(mod, 'approved'));
  await denied(reviewer, deciding(reviewer, 'approved')[0]);
  await denied(reviewer, ...deciding(reviewer, 'approved', D1, { reviewedBy: 'boss2' }));
  await denied(reviewer, ...deciding(reviewer, 'published'));
  await denied(reviewer, ...deciding(reviewer, 'approved', D1,
    { 'values.offsets.dhaka.fajr': 5 }));
  await ok(reviewer, ...deciding(reviewer, 'approved'));
  await denied(reviewer, ...deciding(reviewer, 'rejected')); // decided already
  await ok(boss, ...drafting(D2));
  assert.equal((await read(boss, PT)).reviewedBy, undefined);
  await ok(boss2, ...deciding(boss2, 'rejected', D2));
});

test('a draft replaced meanwhile is not approved unseen', async () => {
  await ok(boss, ...drafting(D1));
  await ok(boss, ...drafting(D2));
  await denied(reviewer, ...deciding(reviewer, 'approved', D1));
  await ok(reviewer, ...deciding(reviewer, 'approved', D2));
});

test('the owner withdraws until the job takes over', async () => {
  const withdraw = (who = boss) => [
    update(PT, { state: 'withdrawn' }), ...audit(who, 'withdrawPrayerTimes', D1)];
  await ok(boss, ...drafting());
  await denied(reviewer, ...withdraw(reviewer));
  await ok(reviewer, ...deciding(reviewer, 'approved'));
  await ok(boss, ...withdraw());
  await denied(reviewer, ...deciding(reviewer, 'approved'));
  await setAdmin(PT, { state: 'publishing' });
  await denied(boss, ...withdraw());
  await ok(admin, create('admin/prayerTimesLive', { at: joined }));
  assert.notEqual(await read(reviewer, 'admin/prayerTimesLive'), 'denied');
  await denied(boss, update('admin/prayerTimesLive', { at: serverTime }));
});

// ── Messages ───────────────────────────────────────────────────────────────

const PQ = 'admin/pushQueue';
const queueing = (extra = {}, who = boss) => [
  set(PQ, {
    texts: { bn: { title: 'শিরোনাম', body: 'লেখা' }, en: { title: 'T', body: 'B' } },
    route: '/timetable', state: 'queued', byUid: who.id, at: serverTime, ...extra,
  }),
  ...audit(who, 'queueMessage', 'push'),
];

test('only the owner queues messages, in the right shape', async () => {
  await denied(boss, queueing()[0]);
  for (const who of [mod, reviewer]) await denied(who, ...queueing({}, who));
  const en = (title, body) => ({ texts: { en: { title, body } } });
  for (const bad of [
    { state: 'sent' }, { byUid: 'mod' }, { at: joined }, { texts: {} },
    { texts: 'x' }, { texts: { fr: { title: 'T', body: 'B' } } }, { more: 1 },
    en('', 'B'), en('T', ''), en('x'.repeat(101), 'B'), en('T', 'x'.repeat(401)),
    en(1, 'B'), { texts: { en: { title: 'T' } } }, { route: 1 },
  ]) await denied(boss, ...queueing(bad));
  await ok(boss, ...queueing(en('x'.repeat(100), 'x'.repeat(400))));
  assert.equal((await read(boss, PQ)).state, 'queued');
  for (const who of [mod, reviewer, 'bela', null]) {
    assert.equal(await read(who, PQ), 'denied');
  }
});

test('a message is withdrawn or replaced only before sending', async () => {
  const withdraw = [
    update(PQ, { state: 'withdrawn' }), ...audit(boss, 'withdrawMessage', 'push')];
  await ok(boss, ...queueing());
  await ok(boss, ...withdraw);
  await ok(boss, ...queueing());
  await setAdmin(PQ, { state: 'sending' });
  await denied(boss, ...withdraw);
  await denied(boss, ...queueing());
  await setAdmin(PQ, { state: 'sent' });
  await denied(boss, ...withdraw);
  await ok(boss, ...queueing());
});

// ── The message on Home ────────────────────────────────────────────────────

const BN = 'admin/banner';
const bannering = (extra = {}, who = boss) => [
  set(BN, {
    bn: 'ঈদ মোবারক', en: '', until: '2027-01-03', state: 'queued', byUid: who.id,
    at: serverTime, ...extra,
  }),
  ...audit(who, 'requestBanner', 'banner'),
];

test('only the owner asks for a message on Home, in the right shape', async () => {
  await denied(boss, bannering()[0]);
  for (const who of [mod, reviewer]) await denied(who, ...bannering({}, who));
  for (const bad of [
    { bn: 'আ'.repeat(201) }, { en: 'x'.repeat(201) }, { bn: 1 }, { until: 3 },
    { until: '2027-01-03T00' }, { state: 'published' }, { byUid: 'mod' },
    { at: joined }, { more: 1 }, { en: remove },
  ]) await denied(boss, ...bannering(bad));
  await ok(boss, ...bannering({ bn: 'আ'.repeat(200), until: '' }));
  await ok(boss, ...bannering({ bn: '', until: '' })); // takes it away
  assert.equal(await commit(admin, set('admin/bannerLive', { bn: 'x' })), 'ok');
  for (const path of [BN, 'admin/bannerLive']) {
    assert.notEqual(await read(boss, path), 'denied');
    for (const who of [mod, reviewer, 'bela', null]) {
      assert.equal(await read(who, path), 'denied');
    }
  }
  await denied(boss, set('admin/bannerLive', { bn: 'y' }));
});

test('it is withdrawn only before publishing starts', async () => {
  const withdraw = [
    update(BN, { state: 'withdrawn' }), ...audit(boss, 'withdrawBanner', 'banner')];
  await ok(boss, ...bannering());
  await denied(boss, withdraw[0]);
  await ok(boss, ...withdraw);
  await ok(boss, ...bannering());
  await setAdmin(BN, { state: 'publishing' });
  await denied(boss, ...withdraw);
  await ok(boss, ...bannering());
});

// ── Tracker sync ───────────────────────────────────────────────────────────

const syncOn = { syncEnabled: true, syncStartedAt: serverTime };
const T = 'users/dina/tracker/2027-02';
const ticks = (...keys) => ({ ticks: Object.fromEntries(keys.map((k) => [k, true])) });
const seedSync = async (on = true, off = false) => {
  await seed({}, { ...flags(false, off), feature_tracker_sync: on });
};

test('sync: only its owner reads or writes the tracker, staff neither', async () => {
  await seedSync();
  await denied('dina', set(T, ticks('09_fast'))); // not switched on yet
  await ok('dina', update('users/dina', syncOn));
  await ok('dina', set(T, ticks('09_fast', '28_quran')));
  assert.deepEqual((await read('dina', T)).ticks, { '09_fast': true, '28_quran': true });
  await ok('dina', update(T, { 'ticks.09_fast': remove, 'ticks.10_isha': true }));
  await ok('dina', update(T, { 'ticks.10_isha': remove, 'ticks.28_quran': remove }));
  for (const other of ['bela', null, staff('mod', 'moderator'), staff('boss', 'owner')]) {
    assert.equal(await read(other, T), 'denied');
    assert.equal(await read(other, 'users/dina/tracker'), 'denied');
    await denied(other, set(T, ticks('09_fast')));
    await denied(other, del(T));
  }
  await ok('dina', del(T));
});

test('sync: only real days and items', async () => {
  await seedSync();
  await ok('dina', update('users/dina', syncOn));
  for (const bad of ['00_fast', '32_fast', '9_fast', '09_other', '09_fast_x', 'x', '09_fast,10_fast']) {
    await denied('dina', set(T, ticks('09_fast', bad)));
  }
  await denied('dina', set(T, { ticks: { '09_fast': false } }));
  await denied('dina', set(T, { ticks: { '09_fast': 'text' } }));
  await denied('dina', set(T, { ticks: 'text' }));
  await denied('dina', set(T, { ...ticks('09_fast'), note: 'x' }));
  for (const month of ['2027-13', '2027-2', 'notes']) {
    await denied('dina', set(`users/dina/tracker/${month}`, ticks('09_fast')));
  }
});

test('sync: a person without a name, who still needs one for groups', async () => {
  await seedSync();
  const { displayName, ...nameless } = user('');
  await denied('finn', create('users/finn', nameless));
  await denied('finn', create('users/finn', { ...nameless, syncEnabled: true }));
  await denied('finn', create('users/finn', { ...nameless, ...syncOn, blocked: true }));
  await denied('finn', create('users/finn',
    { ...nameless, syncEnabled: true, syncStartedAt: joined }));
  await ok('finn', create('users/finn', { ...nameless, ...syncOn, provider: 'google' }));
  await setAdmin('config/flags', { feature_group_khatm: true });
  await denied('gita', create('users/gita', nameless));
  await ok('finn', update('users/finn', { displayName: 'Finn' }));
});

test('sync: starting needs the switch; stopping and deleting always work', async () => {
  for (const [on, off] of [[false, false], [true, true]]) {
    await clear();
    await seedSync(on, off);
    await denied('dina', update('users/dina', syncOn));
    await denied('finn', create('users/finn', user('Finn', syncOn)));
    await setAdmin('users/dina', { syncEnabled: true, syncStartedAt: joined });
    assert.equal(await commit(admin, create(T, ticks('09_fast'))), 'ok');
    await denied('dina', update(T, { 'ticks.10_fast': true }));
    await ok('dina', update('users/dina', { syncEnabled: false, syncStartedAt: remove }), del(T));
  }
});

test('sync: a blocked user can only stop and delete', async () => {
  await seedSync();
  await denied('evan', update('users/evan', syncOn));
  await setAdmin('users/evan', { syncEnabled: true, syncStartedAt: joined });
  const mine = 'users/evan/tracker/2027-02';
  await denied('evan', set(mine, ticks('09_fast')));
  assert.equal(await commit(admin, create(mine, ticks('09_fast'))), 'ok');
  await ok('evan', update('users/evan', { syncEnabled: false, syncStartedAt: remove }), del(mine));
});

test('sync: the switch comes alone, with the real time', async () => {
  await seedSync();
  await setAdmin('config/flags', { feature_group_khatm: true });
  await denied('dina', update('users/dina', { syncEnabled: true }));
  await denied('dina', update('users/dina', { syncEnabled: true, syncStartedAt: joined }));
  await denied('dina', update('users/dina', { ...syncOn, displayName: 'New' }));
  await denied('dina', update('users/dina', { ...syncOn, blocked: true }));
  await denied('dina', update('users/dina', { syncStartedAt: serverTime }));
  await ok('dina', update('users/dina', syncOn));
  await denied('dina', update('users/dina', { syncEnabled: false }));
  await ok('dina', update('users/dina', { displayName: 'New' }));
});

// ── Keep last ──────────────────────────────────────────────────────────────

test('refusals come from the rules, not from the 1000-expression limit', async () => {
  // With `|| true` at the end of every rule, a write passes only if the
  // whole rule was really evaluated within the limit.
  const rules = readFileSync('firebase/firestore.rules', 'utf8');
  const open = rules.replace(
    /(allow [a-z, ]+: if )([^;]+);/g, '$1($2) || true;');
  try {
    await loadRules(open);
    for (const { uid, writes, docs } of limited) {
      await clear();
      assert.equal(await commit(admin, ...docs), 'ok');
      assert.equal(await commit(uid, ...writes), 'ok', JSON.stringify(writes));
    }
  } finally {
    await loadRules(rules);
  }
  assert.ok(limited.length > 0, 'nothing hit the limit: drop this test');
});
