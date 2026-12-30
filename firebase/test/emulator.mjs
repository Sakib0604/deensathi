// A small Firestore REST client for the emulator, so the rule tests need no
// npm packages. Requests carry an unsigned token, which only the emulator
// accepts.
const host = process.env.FIRESTORE_EMULATOR_HOST;
if (!host) throw new Error('Run through the Firebase emulator (see README)');
const project = process.env.GCLOUD_PROJECT ?? 'demo-deensathi';
const root = `projects/${project}/databases/(default)/documents`;
const base = `http://${host}/v1/${root}`;

export const serverTime = Symbol('serverTime');
export const remove = Symbol('remove');
export const increment = (by) => ({ [incrementKey]: by });
const incrementKey = Symbol('increment');

const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
function headers(uid) {
  if (uid === null) return {};
  if (uid === admin) return { authorization: 'Bearer owner' };
  const { id = uid, role, provider = 'anonymous' } = uid;
  const now = Math.floor(Date.now() / 1000);
  const claims = {
    iss: `https://securetoken.google.com/${project}`,
    aud: project,
    sub: id,
    user_id: id,
    iat: now,
    exp: now + 3600,
    firebase: { sign_in_provider: provider, identities: {} },
    ...(role && { role }),
  };
  return { authorization: `Bearer ${b64({ alg: 'none' })}.${b64(claims)}.` };
}

/** Someone signed in with Google, with a staff role (or a made-up one). */
export const staff = (id, role, provider = 'google.com') =>
  ({ id, role, provider });

/** Skips the rules, like the Admin SDK. */
export const admin = Symbol('admin');

function encode(v) {
  if (v === null) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return { integerValue: String(v) };
  if (typeof v === 'string') return { stringValue: v };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(encode) } };
  return { mapValue: { fields: encodeFields(v) } };
}
const encodeFields = (o) =>
  Object.fromEntries(Object.entries(o).map(([k, v]) => [k, encode(v)]));

function decode(v) {
  if ('integerValue' in v) return Number(v.integerValue);
  if ('timestampValue' in v) return new Date(v.timestampValue);
  if ('arrayValue' in v) return (v.arrayValue.values ?? []).map(decode);
  if ('mapValue' in v) return decodeFields(v.mapValue.fields);
  return Object.values(v)[0];
}
const decodeFields = (f = {}) =>
  Object.fromEntries(Object.entries(f).map(([k, v]) => [k, decode(v)]));

const quote = (path) => path.map((p) => `\`${p}\``).join('.');

/** Takes server times out of nested data, as transforms. */
function split(data, path, transforms) {
  const plain = {};
  for (const [k, v] of Object.entries(data)) {
    const here = [...path, k];
    if (v === serverTime) {
      transforms.push({
        fieldPath: quote(here),
        setToServerValue: 'REQUEST_TIME',
      });
    } else if (v?.[incrementKey] !== undefined) {
      transforms.push({
        fieldPath: quote(here),
        increment: encode(v[incrementKey]),
      });
    } else if (v && v.constructor === Object) {
      plain[k] = split(v, here, transforms);
    } else {
      plain[k] = v;
    }
  }
  return plain;
}

/** Creates the document; fails if it exists. */
export function create(path, data) {
  const updateTransforms = [];
  const fields = encodeFields(split(data, [], updateTransforms));
  return {
    update: { name: `${root}/${path}`, fields },
    updateTransforms,
    currentDocument: { exists: false },
  };
}

/** Creates or replaces the document. */
export function set(path, data) {
  const { currentDocument, ...write } = create(path, data);
  return write;
}

/** Changes single fields; keys are dotted paths such as `juz.7`. */
export function update(path, changes) {
  const updateTransforms = [];
  const mask = [];
  const plain = {};
  for (const [dotted, value] of Object.entries(changes)) {
    const parts = dotted.split('.');
    if (value !== serverTime && value?.[incrementKey] === undefined) {
      mask.push(quote(parts));
    }
    if (value === remove) continue;
    let node = plain;
    for (const p of parts.slice(0, -1)) node = node[p] ??= {};
    node[parts.at(-1)] = value;
  }
  const fields = encodeFields(split(plain, [], updateTransforms));
  return {
    update: { name: `${root}/${path}`, fields },
    updateMask: { fieldPaths: mask },
    updateTransforms,
    currentDocument: { exists: true },
  };
}

export const del = (path) => ({ delete: `${root}/${path}` });

/**
 * Sends writes as one batch. Resolves to 'ok', 'denied' or 'limit', or
 * throws. 'limit' is a refusal whose message says that 1000 expressions were
 * evaluated: the emulator evaluates every branch of a failed rule to explain
 * it, so this doesn't mean the decision itself ran out (see the last test).
 */
export async function commit(uid, ...writes) {
  const res = await fetch(`http://${host}/v1/${root}:commit`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers(uid) },
    body: JSON.stringify({ writes }),
  });
  return outcome(res);
}

async function outcome(res) {
  if (res.ok) return 'ok';
  const text = await res.text();
  if (res.status === 403) {
    return text.includes('maximum of 1000 expressions') ? 'limit' : 'denied';
  }
  throw new Error(`${res.status}: ${text}`);
}

export async function read(uid, path) {
  const res = await fetch(`${base}/${path}`, { headers: headers(uid) });
  if (res.status === 404) return null;
  if (!res.ok) return outcome(res);
  return decodeFields((await res.json()).fields);
}

/** The ids in a collection, optionally only where `field` equals `value`. */
export async function list(uid, path, field, value) {
  const at = path.lastIndexOf('/');
  const parent = at < 0 ? '' : `/${path.slice(0, at)}`;
  const res = await fetch(`${base}${parent}:runQuery`, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...headers(uid) },
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId: path.slice(at + 1) }],
        ...(field && {
          where: {
            fieldFilter: {
              field: { fieldPath: field }, op: 'EQUAL', value: encode(value),
            },
          },
        }),
      },
    }),
  });
  if (!res.ok) return outcome(res);
  return (await res.json()).filter((r) => r.document)
    .map((r) => r.document.name.split('/').at(-1)).sort();
}

export async function clear() {
  await fetch(
    `http://${host}/emulator/v1/${root}`,
    { method: 'DELETE' },
  );
}

/** Every document, as writes that put it back after `clear()`. */
export async function snapshot(collections) {
  const writes = [];
  for (const c of collections) {
    const res = await fetch(`${base}/${c}`, { headers: headers(admin) });
    for (const { name, fields } of (await res.json()).documents ?? []) {
      writes.push({ update: { name, fields } });
    }
  }
  return writes;
}

/** Replaces the emulator's rules. */
export async function loadRules(content) {
  const res = await fetch(
    `http://${host}/emulator/v1/projects/${project}:securityRules`,
    {
      method: 'PUT',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        rules: { files: [{ name: 'firestore.rules', content }] },
      }),
    },
  );
  if (!res.ok) throw new Error(await res.text());
}
