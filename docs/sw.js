// Garde toute l'app dans le téléphone : après la première ouverture, Internet n'est plus nécessaire.
const CACHE = 'horloge-1';
const FICHIERS = ['./', 'manifest.webmanifest', 'icone-180.png', 'icone-512.png'];
self.addEventListener('install', e => e.waitUntil(
  caches.open(CACHE).then(c => c.addAll(FICHIERS.map(f => new Request(f, {cache:'reload'})))).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('horloge-') && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  const cle = e.request.mode === 'navigate' ? './' : e.request;
  e.respondWith(caches.open(CACHE).then(async c => {
    const garde = await c.match(cle, {ignoreSearch:true});
    const neuf = fetch(e.request, {cache:'no-cache'}).then(r => { if (r.ok && !r.redirected) c.put(cle, r.clone()); return r; });
    if (garde) { e.waitUntil(neuf.catch(() => {})); return garde; }
    return neuf;
  }));
});
