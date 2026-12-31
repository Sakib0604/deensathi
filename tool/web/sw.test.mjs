// node --test tool/web/sw.test.mjs   (no packages)
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import vm from 'node:vm';

const source = readFileSync(new URL('sw.js', import.meta.url), 'utf8');
const SCOPE = 'https://app.example/base/';
const FIREBASE = 'https://www.gstatic.com/firebasejs/1.0/firebase-app.js';

/** A browser with one server: `server` maps an address to its content. */
function browser(server) {
  const stores = new Map();
  const requests = [];
  const open = async (name) => {
    if (!stores.has(name)) stores.set(name, new Map());
    const store = stores.get(name);
    return {
      match: async (at) => store.get(at)?.clone(),
      put: async (at, response) => void store.set(at, response),
      delete: async (at) => store.delete(at),
      keys: async () => [...store.keys()].map((url) => ({ url })),
    };
  };
  const state = { online: true };
  const fetch = async (target, { integrity } = {}) => {
    const url = target.url ?? target;
    requests.push(url);
    if (!state.online) throw new TypeError('offline');
    const body = server[url];
    // The "checksum" here is simply the content.
    if (integrity !== undefined && integrity !== body) throw new TypeError('integrity');
    return new Response(body ?? '', { status: body === undefined ? 404 : 200 });
  };
  /** Installs a version made of `files` and returns how to talk to it. */
  const install = async (files, core, quran = []) => {
    const listeners = {};
    const self = {
      registration: { scope: SCOPE },
      clients: { claim: async () => {} },
      addEventListener: (type, f) => (listeners[type] = f),
    };
    vm.runInNewContext(
      source
        .replace('{}; /* files */', `${JSON.stringify(files)};`)
        .replace('[]; /* core */', `${JSON.stringify(core)};`)
        .replace('[]; /* quran */', `${JSON.stringify(quran)};`),
      { self, caches: { open }, fetch, URL, console: { warn() {} } },
    );
    const run = async (type, event = {}) => {
      let done;
      listeners[type]({ ...event, waitUntil: (p) => (done = p) });
      await done;
    };
    await run('install');
    return {
      activate: () => run('activate'),
      tell: (loaded, saveData) => run('message', { data: { loaded, saveData } }),
      /** The body it answers with, or null when it leaves it to the browser. */
      get: async (url, { mode = 'cors', method = 'GET' } = {}) => {
        let answer = null;
        listeners.fetch({ request: { url, mode, method }, respondWith: (p) => (answer = p) });
        return answer && (await answer).text();
      },
    };
  };
  const kept = () => [...(stores.get('deensathi-app')?.keys() ?? [])].length;
  return { state, requests, install, kept, server };
}

const v1 = { 'index.html': 'page 1', 'main.dart.js': 'code 1', 'q/সূরা.json': 'text' };
const served = (files) => ({
  [SCOPE]: files['index.html'],
  [`${SCOPE}main.dart.js`]: files['main.dart.js'],
  [encodeURI(`${SCOPE}q/সূরা.json`)]: files['q/সূরা.json'],
  [FIREBASE]: 'firebase',
});
const core = ['index.html', 'main.dart.js'];

test('works offline: every screen, core files, and what was used before', async () => {
  const b = browser(served(v1));
  const sw = await b.install(v1, core);
  await sw.activate();
  const text = encodeURI(`${SCOPE}q/সূরা.json`);
  assert.equal(b.kept(), 2);
  await sw.tell([text, FIREBASE, 'https://other.example/x', `${SCOPE}unknown`]);

  b.state.online = false;
  for (const screen of ['', 'quran/2?ayah=5', 'index.html']) {
    assert.equal(await sw.get(SCOPE + screen, { mode: 'navigate' }), 'page 1');
  }
  assert.equal(await sw.get(`${SCOPE}main.dart.js`), 'code 1');
  assert.equal(await sw.get(text), 'text');
  assert.equal(await sw.get(FIREBASE), 'firebase');
});

test('fetches the Quran after the first visit, unless saving data', async () => {
  const b = browser(served(v1));
  const sw = await b.install(v1, core, ['q/সূরা.json']);
  await sw.tell([], true);
  assert.equal(b.kept(), 2);
  b.state.online = false;
  await sw.tell([]); // tries again next time
  b.state.online = true;
  await sw.tell([]);
  assert.equal(b.kept(), 3);
});

test('leaves everything else to the browser', async () => {
  const sw = await browser(served(v1)).install(v1, core);
  assert.equal(await sw.get(`${SCOPE}version.json`), null);
  assert.equal(await sw.get(`${SCOPE}toString`), null);
  assert.equal(await sw.get('https://firestore.googleapis.com/x'), null);
  assert.equal(await sw.get('https://app.example/other/', { mode: 'navigate' }), null);
  assert.equal(await sw.get(SCOPE, { mode: 'navigate', method: 'POST' }), null);
});

test('a new version loads only what changed and removes the old', async () => {
  const b = browser(served(v1));
  const old = await b.install(v1, core);
  await old.tell([encodeURI(`${SCOPE}q/সূরা.json`)]);
  const v2 = { ...v1, 'main.dart.js': 'code 2' };
  Object.assign(b.server, served(v2));
  b.requests.length = 0;
  const next = await b.install(v2, core);
  assert.deepEqual(b.requests, [`${SCOPE}main.dart.js`]);
  // The running app keeps its own version until the new one takes over.
  assert.equal(await old.get(`${SCOPE}main.dart.js`), 'code 1');
  await next.activate();
  assert.equal(b.kept(), 3);
  b.state.online = false;
  assert.equal(await next.get(`${SCOPE}main.dart.js`), 'code 2');
});

test('a half-uploaded version is not installed', async () => {
  const b = browser(served(v1));
  await assert.rejects(b.install({ ...v1, 'main.dart.js': 'code 2' }, core));
  // A later file from a newer version is passed on, never kept.
  const sw = await b.install(v1, core);
  const text = encodeURI(`${SCOPE}q/সূরা.json`);
  b.server[text] = 'newer';
  assert.equal(await sw.get(text), 'newer');
  assert.equal(b.kept(), 2);
});
