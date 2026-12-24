// 離線快取：每次打開都先抓最新版，沒網路時才用存下來的版本
// 改了網站內容後，把 VERSION 數字加一，舊的快取就會被清掉
const VERSION = 'gm-cny-v29';
const CORE = ['./', './index.html', './config.js', './local-db.js', './vendor/qrcode.js', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png', './icons/apple-touch-icon.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(VERSION).then(c => c.addAll(CORE)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== VERSION).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // 本站的頁面與設定：先抓網路（拿到最新版），失敗才用快取
  if (url.origin === location.origin) {
    const key = req.mode === 'navigate' ? url.pathname.replace(/\/$/, '/index.html') : req;
    e.respondWith(fetch(req, {cache: 'no-store'}).then(r => {
      if (r.ok) { const copy = r.clone(); caches.open(VERSION).then(c => c.put(key, copy)); }
      return r;
    }).catch(() => caches.match(key).then(hit => hit || caches.match('./index.html'))));
    return;
  }
  // Google 字型：先用快取，沒有才抓網路
  if (/fonts\.(googleapis|gstatic)\.com$/.test(url.hostname)) {
    e.respondWith(caches.match(req).then(hit => hit || fetch(req).then(r => {
      if (r.ok || r.type === 'opaque') { const copy = r.clone(); caches.open(VERSION).then(c => c.put(req, copy)); }
      return r;
    })));
  }
  // 其他（LINE、資料庫）：不經過快取
});
