// Keeps the files of the app, never anything about the person. The server is
// always asked first, so a new version shows up at the next visit.
const NAME = "fit-persona-app";
const scope = self.registration.scope;

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()));

const isOurs = (url) => url.startsWith(scope);

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET" || !isOurs(request.url)) return;
  event.respondWith(answer(request, event));
});

async function answer(request, event) {
  const cache = await caches.open(NAME);
  try {
    const response = await fetch(request);
    if (response.status === 200) {
      event.waitUntil(cache.put(request, response.clone()).catch(() => {}));
    }
    return response;
  } catch (error) {
    const kept = await cache.match(request, { ignoreSearch: true });
    if (kept) return kept;
    throw error;
  }
}

// After the app has started: what it loaded, and what it may need later.
self.addEventListener("message", (event) => {
  if (event.data?.keep) event.waitUntil(keep(event.data.keep));
});

async function keep(used) {
  const cache = await caches.open(NAME);
  const answer = await fetch(new URL("files.json", scope), { cache: "no-store" });
  if (!answer.ok) return;
  const list = answer.clone();
  const { version, files } = await answer.json();
  const before = await cache.match("version");
  const same = before && (await before.text()) === version;
  const wanted = new Set([...used.filter(isOurs), ...files.map((f) => new URL(f, scope).href)]);
  await cache.put("files.json", list);
  let complete = true;
  for (const url of wanted) {
    if (same && (await cache.match(url, { ignoreSearch: true }))) continue;
    try {
      await cache.add(url);
    } catch (_) {
      complete = false;
    }
  }
  // Without this the next visit goes on where this one stopped.
  if (complete) await cache.put("version", new Response(version));
}

// Reminders are shown through this worker, because phones ask for that.
self.addEventListener("notificationclick", (event) => {
  event.notification.close();
  event.waitUntil(
    self.clients.matchAll({ type: "window" }).then((open) =>
      open.length ? open[0].focus() : self.clients.openWindow(scope)
    ),
  );
});
