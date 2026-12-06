self.addEventListener("install", (event) => {
    self.skipWaiting();
});

self.addEventListener("activate", (event) => {
    event.waitUntil(self.clients.claim());
});

self.addEventListener("push", function (event) {
    let body = "You have a new notification!";
    let title = "BNet Notification";
    let url = self.registration.scope || "/";
    if (event.data) {
        try {
            const payload = event.data.json();
            body = payload.body || body;
            title = payload.title || title;
            url = payload.url || url;
        } catch (e) {
            body = event.data.text() || body;
        }
    }

    const iconUrl = new URL("App/icon.png", self.location).href;

    const options = {
        body: body,
        icon: iconUrl,
        badge: iconUrl,
        data: {
            url: url
        }
    };

    event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener("notificationclick", function (event) {
    event.notification.close();
    const fallbackUrl = self.registration.scope || "/";
    const url = event.notification.data && event.notification.data.url ? event.notification.data.url : fallbackUrl;

    event.waitUntil(
        clients.matchAll({ type: "window", includeUncontrolled: true }).then((windowClients) => {
            for (const client of windowClients) {
                if (client.url === url && "focus" in client) {
                    return client.focus();
                }
            }
            if (clients.openWindow) {
                return clients.openWindow(url);
            }
        })
    );
});