// Shown when an invite link opens in a browser instead of the app. The code
// stays in this page: nothing is sent anywhere.
const show = (id) => { document.getElementById(id).hidden = false; };
const code = location.pathname.match(/^\/join\/([A-Za-z0-9_-]{22})\/?$/)?.[1];

if (!code) {
  show('broken');
} else {
  show('invite');
  document.getElementById('code').textContent = code;

  const staging = location.hostname.startsWith('deen-sathi-staging');
  const app = 'com.studio71.deensathi' + (staging ? '.staging' : '');
  const store = 'https://play.google.com/store/apps/details?id=com.studio71.deensathi';
  document.getElementById('store').href = store;
  if (/Android/i.test(navigator.userAgent)) {
    // Opens the app even when Android hasn't verified the link.
    document.getElementById('open').href =
      `intent://${location.host}/join/${code}#Intent;scheme=https;package=${app};`
      + `S.browser_fallback_url=${encodeURIComponent(store)};end`;
    show('open');
  }

  document.getElementById('copy').addEventListener('click', async () => {
    const status = document.getElementById('copied');
    try {
      await navigator.clipboard.writeText(code);
      status.textContent = 'কোড কপি হয়েছে · Code copied';
    } catch {
      status.textContent = 'কোডটি চেপে ধরে কপি করুন · Press and hold the code to copy it';
    }
  });
}
