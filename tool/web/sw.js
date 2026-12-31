// The web app's offline copy. finish_build.py puts it into the build and fills
// in FILES (every file of this version with its checksum) and CORE.
//
// Core files are fetched at once, the Quran (Arabic and the first Bangla
// translation, about 1 MB) quietly after the first visit, and the rest (the
// drawing engine this browser needs, other translations) when first used. A new version waits until every window
// of the app is closed, so a running app never mixes two versions.
const FILES = {}; /* files */
const CORE = []; /* core */
const QURAN = []; /* quran */

const APP = 'deensathi-app';
const LIBRARIES = 'deensathi-libraries';
// Google's addresses contain a version, so a copy never goes stale.
const LIBRARY_HOSTS = [
  'https://www.gstatic.com/firebasejs/',
  'https://fonts.gstatic.com/',
];

const scope = self.registration.scope;
const has = (path) => Object.hasOwn(FILES, path);
// Hosts redirect /index.html to /, and a redirect can't answer a navigation.
const address = (path) => new URL(path === 'index.html' ? './' : encodeURI(path), scope).href;
const key = (path) => `${new URL(encodeURI(path), scope).href}?${encodeURIComponent(FILES[path])}`;

/** From the server, only if it is exactly this version's file. */
async function download(path) {
  const options = { integrity: FILES[path] };
  let response;
  try {
    response = await fetch(address(path), options);
  } catch {
    // The browser may have kept an older one.
    response = await fetch(address(path), { ...options, cache: 'reload' });
  }
  if (!response.ok) throw new Error(`${path}: ${response.status}`);
  return response;
}

async function appFile(path) {
  const cache = await caches.open(APP);
  const kept = await cache.match(key(path));
  if (kept) return kept;
  const response = await download(path);
  await keep(cache, key(path), response);
  return response;
}

async function library(url) {
  const cache = await caches.open(LIBRARIES);
  const kept = await cache.match(url);
  if (kept) return kept;
  const response = await fetch(url, { mode: 'cors', credentials: 'omit' });
  if (response.ok) await keep(cache, url, response);
  return response;
}

/** A full disk must not stop the app. */
async function keep(cache, at, response) {
  try {
    await cache.put(at, response.clone());
  } catch (e) {
    console.warn('Not kept for offline use', at, e);
  }
}

/** The file of this version behind an address, or null. */
function pathOf(url) {
  if (!url.startsWith(scope)) return null;
  const path = decodeURI(new URL(url).pathname.slice(new URL(scope).pathname.length));
  return has(path) ? path : null;
}
const isLibrary = (url) => LIBRARY_HOSTS.some((host) => url.startsWith(host));

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(APP);
    // Unlike later on, a file that can't be kept stops the installation.
    await Promise.all(CORE.map(async (path) => {
      if (!(await cache.match(key(path)))) await cache.put(key(path), await download(path));
    }));
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(APP);
    const current = new Set(Object.keys(FILES).map(key));
    for (const { url } of await cache.keys()) {
      if (!current.has(url)) await cache.delete(url);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  if (isLibrary(request.url)) {
    event.respondWith(library(request.url));
    return;
  }
  if (!request.url.startsWith(scope)) return;
  // Every screen's address is the same page.
  const path = request.mode === 'navigate' ? 'index.html' : pathOf(request.url);
  if (path === null || !has(path)) return;
  event.respondWith(appFile(path).catch(() => fetch(request)));
});

// On the first visit the page loads before this worker runs; it then tells
// which files it needed, so they are there without internet too.
self.addEventListener('message', (event) => {
  if (!Array.isArray(event.data?.loaded)) return;
  event.waitUntil((async () => {
    await Promise.allSettled(event.data.loaded.map((url) => {
      if (isLibrary(url)) return library(url);
      const path = pathOf(url);
      return path === null ? null : appFile(path);
    }));
    if (event.data.saveData) return;
    // One after another, so it never slows down what the user does. If the
    // browser stops it halfway, the next visit goes on from there.
    for (const path of QURAN) {
      try {
        await appFile(path);
      } catch {
        return;
      }
    }
  })());
});
