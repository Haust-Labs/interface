// Served instead of the app's service worker while the DEX is in maintenance
// (see default.conf.template). The app's worker serves a precached index.html,
// which would keep returning users on the app. This worker replaces it, drops
// it and its caches, and reloads the open tabs so they get the maintenance page.
// After maintenance the app registers its own worker again.
self.addEventListener('install', () => {
  self.skipWaiting()
})

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      await self.registration.unregister()
      const keys = await caches.keys()
      await Promise.all(keys.map((key) => caches.delete(key)))
      const clients = await self.clients.matchAll({ type: 'window' })
      // navigate() is missing in old browsers and rejects for tabs this worker
      // does not control; those tabs get the maintenance page on their next load.
      await Promise.allSettled(
        clients.filter((client) => 'navigate' in client).map((client) => client.navigate(client.url))
      )
    })()
  )
})
