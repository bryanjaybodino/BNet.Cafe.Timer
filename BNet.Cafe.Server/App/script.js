const ua = navigator.userAgent.toLowerCase();
const isIOS = /iphone|ipad|ipod/.test(ua);
const isSafari = isIOS || (ua.includes("safari") && !ua.includes("chrome") && !ua.includes("crios") && !ua.includes("android"));

const installBtn = document.getElementById("installBtn");
const messageEl = document.getElementById("message");

let deferredPrompt = null;
let promptTimer = null;

function isStandalone() {
    return window.matchMedia("(display-mode: standalone)").matches || window.navigator.standalone === true;
}

function showInstalledState() {
    installBtn.classList.remove("d-none");
    installBtn.innerText = "Installed";
    installBtn.disabled = true;
    messageEl.innerText = "Welcome back! The app is already installed.";
}

installBtn.classList.add("d-none");

if (isStandalone()) {
    showInstalledState();
} else if (isSafari) {
    installBtn.classList.remove("d-none");
    installBtn.innerText = "How to Install";
    messageEl.innerText = "To install: Tap Share → Add to Home Screen.";

    installBtn.addEventListener("click", () => {
        alert(
            "iOS / Safari Installation Steps:\n\n" +
            "1. Tap the Share button\n" +
            "2. Choose 'Add to Home Screen'\n" +
            "3. Confirm installation"
        );
    });
} else {
    window.addEventListener("beforeinstallprompt", (e) => {
        e.preventDefault();
        deferredPrompt = e;
        clearTimeout(promptTimer);

        installBtn.disabled = false;
        installBtn.innerHTML = '<i class="bi bi-box-arrow-in-down me-2"></i>Install App';
        installBtn.classList.remove("d-none");
        messageEl.innerText = "Your app is ready for installation.";
    });

    installBtn.addEventListener("click", async () => {
        if (!deferredPrompt) return;

        deferredPrompt.prompt();
        const { outcome } = await deferredPrompt.userChoice;

        if (outcome === "accepted") {
            installBtn.innerHTML = '<span class="spinner-border spinner-border-sm"></span> Installing...';
            installBtn.disabled = true;
        }

        deferredPrompt = null;
    });

    window.addEventListener("appinstalled", () => {
        deferredPrompt = null;
        showInstalledState();
    });

    promptTimer = setTimeout(() => {
        if (!deferredPrompt && !isStandalone()) {
            installBtn.classList.remove("d-none");
            installBtn.innerText = "Install via Browser Menu";
            installBtn.disabled = true;
            messageEl.innerText = "Automatic prompt not available. Check your browser menu to install.";
        }
    }, 5000);
}

if ("serviceWorker" in navigator) {
    window.addEventListener("load", () => {
        navigator.serviceWorker
            .register("service-worker.js")
            .catch((err) => console.error("Service worker registration failed:", err));
    });
}