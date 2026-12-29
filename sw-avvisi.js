// Avvisi delle mail. Non tiene copie delle pagine: serve solo a mostrare gli avvisi.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('push', e => {
  let d = {};
  try { d = e.data ? e.data.json() : {}; } catch (x) {}
  e.waitUntil(self.registration.showNotification(d.t || 'Nuova mail', {
    body: d.b || 'Tocca per aprire la posta in arrivo.', icon: 'icon-192.png', tag: d.id ? 'mail-' + d.id : 'mail', renotify: true, data: { id: d.id || '' }
  }));
});
self.addEventListener('notificationclick', e => {
  e.notification.close();
  const id = (e.notification.data || {}).id || '', base = new URL('./', self.registration.scope);
  e.waitUntil((async () => {
    const aperte = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    // riusa il gestionale se e gia aperto (non Arredi, la copia di prova o la finestra dei preventivi)
    const c = aperte.find(x => { const u = new URL(x.url); return (u.pathname === base.pathname || u.pathname === base.pathname + 'index.html') && !u.searchParams.get('pagina'); });
    if (c) { try { await c.focus(); c.postMessage({ apriPosta: 1, id }); return; } catch (x) {} }
    await self.clients.openWindow(base.href + '?apri=posta' + (id ? '&mail=' + encodeURIComponent(id) : ''));
  })());
});
