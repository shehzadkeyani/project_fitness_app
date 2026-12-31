{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  onEntrypointLoaded: async (loader) => {
    const app = await loader.initializeEngine();
    document.getElementById("loading").remove();
    await app.runApp();
    keepForOffline();
  },
});

// Keeps the app itself in this browser, so it also opens without a connection.
async function keepForOffline() {
  if (!("serviceWorker" in navigator)) return;
  try {
    await navigator.serviceWorker.register("service_worker.js");
    const { active } = await navigator.serviceWorker.ready;
    const used = performance.getEntriesByType("resource").map((r) => r.name);
    active.postMessage({ keep: [document.baseURI, ...used] });
  } catch (_) {
    // Private windows may not allow it. The app works, but only online.
  }
}
