const CACHE_NAME = "monetatribe-shell-v10";
const APP_SHELL = [
    "./index.html",
    "./style.css",
    "./script.js",
    "./supabase-config.js",
    "./manifest.webmanifest",
    "./monetatribe-family-mark.png",
    "./monetatribe-family-icon.png",
    "./monetatribe-logo.png",
    "./pwa-icon-192.png",
    "./pwa-icon-512.png",
    "./pwa-icon-512-maskable.png",
    "./privacy-policy.html",
    "./terms-and-conditions.html",
    "./avatars/teen-boy.svg",
    "./avatars/teen-girl.svg",
    "./avatars/adult-man.svg",
    "./avatars/adult-woman.svg",
    "./avatars/grandpa.svg",
    "./avatars/grandma.svg"
];

self.addEventListener("install", event => {
    event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(APP_SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", event => {
    event.waitUntil(caches.keys().then(keys => Promise.all(
        keys.filter(key => key.startsWith("monetatribe-shell-") && key !== CACHE_NAME)
            .map(key => caches.delete(key))
    )).then(() => self.clients.claim()));
});

self.addEventListener("fetch", event => {
    const request = event.request;
    const url = new URL(request.url);
    if (request.method !== "GET" || url.origin !== self.location.origin) return;

    event.respondWith((async () => {
        const cache = await caches.open(CACHE_NAME);
        try {
            const response = await fetch(request);
            if (response.ok && response.type === "basic") cache.put(request, response.clone());
            return response;
        } catch (error) {
            const cached = await cache.match(request);
            if (cached) return cached;
            if (request.mode === "navigate") {
                const appPage = await cache.match(new URL("./index.html", self.registration.scope).href);
                if (appPage) return appPage;
            }
            throw error;
        }
    })());
});
