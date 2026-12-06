function bufferToBase64(buffer) {
    if (!buffer) return "";
    const bytes = new Uint8Array(buffer);
    let binary = "";
    for (let i = 0; i < bytes.byteLength; i++) {
        binary += String.fromCharCode(bytes[i]);
    }
    return btoa(binary);
}

function urlBase64ToUint8Array(base64String) {
    const padding = "=".repeat((4 - (base64String.length % 4)) % 4);
    const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/");
    const rawData = window.atob(base64);
    const outputArray = new Uint8Array(rawData.length);
    for (let i = 0; i < rawData.length; ++i) {
        outputArray[i] = rawData.charCodeAt(i);
    }
    return outputArray;
}

if ("serviceWorker" in navigator) {
    //console.log("Has SW: true", navigator.serviceWorker);

    navigator.serviceWorker.register("Assets/WebPush/service-worker.js")
        .then(async (reg) => {
            //console.log("Registered:", reg.scope, "active:", reg.active, "waiting:", reg.waiting, "installing:", reg.installing);

            const worker = reg.active || reg.waiting || reg.installing;
            if (!worker) {
                throw new Error("No service worker instance found on registration.");
            }

            if (worker.state !== "activated") {
                await new Promise((resolve) => {
                    worker.addEventListener("statechange", () => {
                        if (worker.state === "activated") resolve();
                    });
                });
            }

             //console.log("Worker activated:", reg);

            if (Notification.permission === "default") {
                const permission = await Notification.requestPermission();
             //console.log("Permission result:", permission);
                if (permission !== "granted") {
                    throw new Error("Notification permission not granted: " + permission);
                }
            } else if (Notification.permission === "denied") {
                throw new Error("Notification permission is blocked in browser settings.");
            }

            let subscription = await reg.pushManager.getSubscription();
            //console.log("Current subscription:", subscription);

            if (!subscription) {
                if (!window.WebPushPublicKey) {
                    throw new Error("window.WebPushPublicKey is missing or empty.");
                }
                const applicationServerKey = typeof window.WebPushPublicKey === "string"
                    ? urlBase64ToUint8Array(window.WebPushPublicKey)
                    : window.WebPushPublicKey;

                //console.log("Subscribing with applicationServerKey...");
                subscription = await reg.pushManager.subscribe({
                    userVisibleOnly: true,
                    applicationServerKey: applicationServerKey
                });
                //console.log("New subscription created:", subscription);
            }

            const endpoint = subscription.endpoint;
            const p256dh = bufferToBase64(subscription.getKey("p256dh"));
            const auth = bufferToBase64(subscription.getKey("auth"));

            const payload = { endpoint, p256dh, auth };

            const endpoint_api = /\.aspx$/i.test(window.location.pathname)
                ? window.location.pathname.replace(/[^\/]+\.aspx$/i, "Ashx/PushNotificationSaveHandler.ashx")
                : window.location.pathname.replace(/[^\/]+$/i, "Ashx/PushNotificationSaveHandler.ashx");

            //console.log("Saving subscription to:", window.location.origin + endpoint_api);

            const response = await fetch(window.location.origin + endpoint_api, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(payload)
            });

            if (!response.ok) {
                const errText = await response.text();
                throw new Error(`Save failed (${response.status}): ${errText}`);
            }

            return response.json();
        })
        .then((result) => {
           //console.log("Subscription saved:", result);
        })
        .catch((err) => {
            //console.error("SW error:", err);
        });
} else {
    //console.warn("Has SW: false - serviceWorker not available in navigator.");
}

function SendPushNotification(title, body, url) {
    var endpoint = window.location.pathname.replace(/[^\/]+$/i, "Ashx/PushNotificationSendHandler.ashx");
    var params = new URLSearchParams({ title: title, body: body, url: url });
    var fullUrl = endpoint + "?" + params.toString();

    //console.log("Calling push handler:", fullUrl);

    fetch(fullUrl, { method: "GET" })
        .then(async (response) => {
            const text = await response.text();
            //console.log("Handler response:", response.status, text);
            if (!response.ok) {
                throw new Error(`HTTP ${response.status}: ${text}`);
            }
        })
        .catch((error) => console.error("Error sending push notification:", error));
}