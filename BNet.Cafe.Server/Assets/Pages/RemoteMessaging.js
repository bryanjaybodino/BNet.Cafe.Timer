'use strict';

const textEncoderRemoteMessaging = new TextEncoder();
const textDecoderRemoteMessaging = new TextDecoder('utf-8');
let serverWsRemoteMessaging = null;
let browserWsRemoteMessaging = null;
let coinslotWsRemoteMessaging = null;   // kiosk <-> server coinslot channel (/ws/coinslot)
let pendingServerWsMessages = [];       // queue for 0x02 messages when /ws/server is reconnecting
let isFetchingNotifications = false;
let kioskReady = false;
let lastKioskReadySent = null;
let kioskBusy = false;            // kiosk number modal (modalNumberDisplay) is open
let lastKioskBusySent = null;
let kioskBusyTarget = '';   // PC selected on the kiosk while the modal is open
let connectedWsClientsSet = new Set();
let wsClientStatusListeners = [];
let onlineClientsPollTimer = null;

// Only the kiosk page has the "press any key" lock screen.
function isKioskPage() {
    return !!document.getElementById('pressAnyKeyScreen');
}

// Send one binary frame (opcode + JSON) on the coinslot channel.
function sendCoinslotFrame(opcode, payloadObject) {
    const ws = coinslotWsRemoteMessaging;
    if (!ws || ws.readyState !== WebSocket.OPEN) return false;

    const jsonBytes = textEncoderRemoteMessaging.encode(JSON.stringify(payloadObject));
    const fullPayload = new Uint8Array(1 + jsonBytes.length);
    fullPayload[0] = opcode;
    fullPayload.set(jsonBytes, 1);
    ws.send(fullPayload.buffer);
    return true;
}

// Tell the server whether this kiosk's bill-acceptor board is usable (opcode 0x23 on /ws/coinslot).
// Setup.cs only marks the coinslot "Available" (and enables every client's Insert Coin button)
// when a /ws/coinslot socket reports Ready = true.
function sendKioskStatus(ready, force) {
    kioskReady = !!ready;
    if (!isKioskPage()) return;
    if (!coinslotWsRemoteMessaging || coinslotWsRemoteMessaging.readyState !== WebSocket.OPEN) return;
    if (!force && lastKioskReadySent === kioskReady) return;

    lastKioskReadySent = kioskReady;
    sendCoinslotFrame(0x23, { Ready: kioskReady });
}

// Tell the server the kiosk's number modal is open/closed (opcode 0x24 on /ws/coinslot).
// The server relays it to every client PC so their Insert Coin button is disabled while the kiosk is in use.
function sendKioskBusy(busy, force, target) {
    kioskBusy = !!busy;
    kioskBusyTarget = kioskBusy ? (target || '') : '';
    if (!isKioskPage()) return;
    if (!coinslotWsRemoteMessaging || coinslotWsRemoteMessaging.readyState !== WebSocket.OPEN) return;

    const key = kioskBusy + '|' + kioskBusyTarget;
    if (!force && lastKioskBusySent === key) return;

    lastKioskBusySent = key;
    sendCoinslotFrame(0x24, { Busy: kioskBusy, TargetClient: kioskBusyTarget });
}

// Determine handler endpoint path dynamically
function getHandlerEndpoint(handlerName) {
    return /\.aspx$/i.test(window.location.pathname)
        ? window.location.pathname.replace(/[^\/]+\.aspx$/i, 'Ashx/' + handlerName)
        : window.location.pathname.replace(/[^\/]+$/i, 'Ashx/' + handlerName);
}

// Convert date/time string to 'hh:mm tt' format (e.g., "03:45 PM")
function format12HourTime(timeStr, dateStr) {
    let dateObj = null;

    if (dateStr && timeStr) {
        dateObj = new Date(`${dateStr} ${timeStr}`);
    } else if (timeStr) {
        dateObj = new Date(`1970-01-01 ${timeStr}`);
    }

    if (!dateObj || isNaN(dateObj.getTime())) {
        if (timeStr && timeStr.includes(':')) {
            const parts = timeStr.split(':');
            let hours = parseInt(parts[0], 10);
            const minutes = parts[1] || '00';
            if (!isNaN(hours)) {
                const ampm = hours >= 12 ? 'PM' : 'AM';
                hours = hours % 12 || 12;
                const formattedHours = hours < 10 ? '0' + hours : hours;
                return `${formattedHours}:${minutes} ${ampm}`;
            }
        }
        return timeStr || '';
    }

    let hours = dateObj.getHours();
    const minutes = dateObj.getMinutes();
    const ampm = hours >= 12 ? 'PM' : 'AM';
    hours = hours % 12 || 12;
    const formattedHours = hours < 10 ? '0' + hours : hours;
    const formattedMinutes = minutes < 10 ? '0' + minutes : minutes;

    return `${formattedHours}:${formattedMinutes} ${ampm}`;
}

// Fetch active (non-deleted) chat messages from GetChatMessagesHandler.ashx
function fetchAndRenderNotifications(playSoundIfNew = false) {
    if (isFetchingNotifications) return;
    isFetchingNotifications = true;

    const endpoint = getHandlerEndpoint('GetChatMessagesHandler.ashx') + '?isDeleted=false';

    fetch(endpoint)
        .then(response => response.json())
        .then(res => {
            if (res && res.success && Array.isArray(res.data)) {
                const messages = res.data;

                // Only play sound if requested and active message count is greater than zero
                if (playSoundIfNew && messages.length > 0) {
                    playNotificationSound();
                }

                renderNotificationUI(messages);
            } else {
                renderNotificationUI([]);
            }
        })
        .catch(err => {
            console.error('Error fetching chat notifications:', err);
            renderNotificationUI([]);
        })
        .finally(() => {
            isFetchingNotifications = false;
        });
}

// Pure JS execution to delete single message called from ChatMessage.ascx modal
function deleteSingleMessageJS(msgId) {
    if (!msgId) return;

    const deleteEndpoint = getHandlerEndpoint('DeleteChatMessagesHandler.ashx') + '?id=' + encodeURIComponent(msgId);

    fetch(deleteEndpoint)
        .then(res => res.json())
        .then(res => {
            if (res && res.success) {
                // Close modal and refresh UI list
                if (typeof closeChatMessageModal === 'function') {
                    closeChatMessageModal();
                }
                fetchAndRenderNotifications();
            } else {
                alert(res.message || "Failed to delete message.");
            }
        })
        .catch(err => {
            console.error("Error deleting message:", err);
            alert("An error occurred while deleting the message.");
        });
}

// Delete all non-deleted messages via DeleteChatMessagesHandler.ashx
function clearAllChatNotifications() {
    const endpoint = getHandlerEndpoint('GetChatMessagesHandler.ashx') + '?isDeleted=false';

    fetch(endpoint)
        .then(res => res.json())
        .then(res => {
            if (res && res.success && Array.isArray(res.data) && res.data.length > 0) {
                const deletePromises = res.data.map(item => {
                    const msgId = item.id || item.Id || item.DBId;
                    const deleteEndpoint = getHandlerEndpoint('DeleteChatMessagesHandler.ashx') + '?id=' + encodeURIComponent(msgId);
                    return fetch(deleteEndpoint);
                });

                return Promise.all(deletePromises);
            }
        })
        .then(() => {
            fetchAndRenderNotifications();
            toggleNotifDropdown(false);
        })
        .catch(err => {
            console.error('Error clearing chat notifications:', err);
        });
}

// Render UI using database records
function renderNotificationUI(messages) {
    const badge = document.getElementById('notifBadge');
    const notifList = document.getElementById('notifList');

    // 1. Update Badge Count
    const count = messages.length;
    if (badge) {
        if (count > 0) {
            badge.textContent = count > 99 ? '99+' : count;
            badge.classList.remove('d-none');
            badge.classList.add('pulse');
        } else {
            badge.classList.add('d-none');
            badge.classList.remove('pulse');
        }
    }

    // 2. Render List
    if (!notifList) return;

    if (count === 0) {
        notifList.innerHTML = '<div class="notif-empty" id="emptyNotifMsg">No new messages</div>';
        return;
    }

    notifList.innerHTML = '';
    messages.forEach(item => {
        const div = document.createElement('div');
        div.className = 'notif-item';

        const msgId = item.id || item.Id || item.DBId;
        const computerName = item.computerName || item.ComputerName || 'Terminal';
        const messageText = item.message || item.Message || '';
        const timeCreated = item.timeCreated || item.TimeCreated || '';
        const dateCreated = item.dateCreated || item.DateCreated || '';

        const formattedTime = format12HourTime(timeCreated, dateCreated);

        div.innerHTML = `
            <div class="notif-item-title" style="display: flex; justify-content: space-between; align-items: center;">
                <span><i class="fas fa-comment-dots"></i> ${escapeHtml(computerName)}</span>
                <span class="notif-item-time" style="font-weight: normal; font-size: 11px; opacity: 0.8;">${escapeHtml(formattedTime)}</span>
            </div>
            <div class="notif-item-msg" style="margin-top: 4px;">${escapeHtml(messageText)}</div>
        `;

        // Open modal on click without postback
        div.onclick = (e) => {
            e.preventDefault();
            e.stopPropagation();
            toggleNotifDropdown(false);

            if (typeof openChatMessageModal === 'function') {
                openChatMessageModal(msgId, computerName, messageText, formattedTime);
            } else {
                console.error("openChatMessageModal function is not defined. Ensure ChatMessage.ascx is included on the page.");
            }
        };

        notifList.appendChild(div);
    });
}

// WebSocket URL builder: localhost / IP address -> port 2050, domain -> same host as the page.
// Uses wss:// automatically when the page is served over HTTPS.
function buildWsUrl(path) {
    const { protocol, hostname, host } = window.location;
    const proto = protocol === 'https:' ? 'wss://' : 'ws://';
    const isLocalOrIp = hostname === 'localhost'
        || /^\d{1,3}(\.\d{1,3}){3}$/.test(hostname)   // IPv4, e.g. 192.168.1.10
        || hostname.startsWith('[');                    // IPv6, e.g. [::1]
    return proto + (isLocalOrIp ? hostname + ':2050' : host) + path;
}

function notifyWsClientStatusChange() {
    const snapshot = Array.from(connectedWsClientsSet);
    wsClientStatusListeners.forEach(fn => {
        try { fn(snapshot); } catch (e) { console.error(e); }
    });
}

function onWsClientStatusChange(callback) {
    if (typeof callback === 'function') {
        wsClientStatusListeners.push(callback);
        callback(Array.from(connectedWsClientsSet));
    }
}

function isClientWsConnected(clientName) {
    if (!clientName) return false;
    return connectedWsClientsSet.has(String(clientName).trim().toUpperCase());
}

function fetchOnlineWsClients() {
    const wsUrl = buildWsUrl('/online-clients');
    const httpUrl = wsUrl.replace(/^wss:\/\//i, 'https://').replace(/^ws:\/\//i, 'http://');

    return fetch(httpUrl, { cache: 'no-store' })
        .then(res => {
            if (!res.ok) throw new Error('Failed to fetch online WS clients');
            return res.json();
        })
        .then(data => {
            const nextSet = new Set(
                Array.isArray(data && data.clients)
                    ? data.clients.map(c => String(c || '').trim().toUpperCase()).filter(Boolean)
                    : []
            );
            let changed = nextSet.size !== connectedWsClientsSet.size;
            if (!changed) {
                for (const name of nextSet) {
                    if (!connectedWsClientsSet.has(name)) {
                        changed = true;
                        break;
                    }
                }
            }
            connectedWsClientsSet = nextSet;
            if (changed) notifyWsClientStatusChange();
            return Array.from(connectedWsClientsSet);
        })
        .catch(() => {
            if (connectedWsClientsSet.size > 0) {
                connectedWsClientsSet = new Set();
                notifyWsClientStatusChange();
            }
            return [];
        });
}

function flushPendingServerWsMessages() {
    if (!serverWsRemoteMessaging || serverWsRemoteMessaging.readyState !== WebSocket.OPEN) return;
    while (pendingServerWsMessages.length > 0) {
        const msg = pendingServerWsMessages.shift();
        const jsonBytes = textEncoderRemoteMessaging.encode(JSON.stringify(msg));
        const fullPayload = new Uint8Array(1 + jsonBytes.length);
        fullPayload[0] = 0x02;
        fullPayload.set(jsonBytes, 1);
        serverWsRemoteMessaging.send(fullPayload.buffer);
    }
}

// WebSocket Connection - Outbound to PC
function connectServerWebSocket() {
    if (serverWsRemoteMessaging && (serverWsRemoteMessaging.readyState === WebSocket.OPEN || serverWsRemoteMessaging.readyState === WebSocket.CONNECTING)) {
        return;
    }
    const endpoint = buildWsUrl('/ws/server');
    serverWsRemoteMessaging = new WebSocket(endpoint);
    serverWsRemoteMessaging.binaryType = 'arraybuffer';

    serverWsRemoteMessaging.onopen = function () {
        flushPendingServerWsMessages();
    };

    serverWsRemoteMessaging.onclose = function () {
        setTimeout(connectServerWebSocket, 3000);
    };
}

function sendTextMessageToPC(targetClient, messageContent) {
    if (!targetClient || !messageContent) return false;

    const payloadObject = { TargetClient: targetClient, Message: messageContent };

    if (!serverWsRemoteMessaging || serverWsRemoteMessaging.readyState !== WebSocket.OPEN) {
        pendingServerWsMessages.push(payloadObject);
        connectServerWebSocket();
        return false;
    }

    const jsonBytes = textEncoderRemoteMessaging.encode(JSON.stringify(payloadObject));
    const fullPayload = new Uint8Array(1 + jsonBytes.length);
    fullPayload[0] = 0x02;
    fullPayload.set(jsonBytes, 1);

    serverWsRemoteMessaging.send(fullPayload.buffer);
    return true;
}

function sendVolumeCommandToPC(targetClient, action) {
    if (!targetClient || !action) return false;
    return sendTextMessageToPC(targetClient, `VOLUME:${String(action).toUpperCase()}`);
}

function sendVolumeLevelToPC(targetClient, percent) {
    if (!targetClient) return false;
    const clamped = Math.max(0, Math.min(100, parseInt(percent, 10) || 0));
    return sendTextMessageToPC(targetClient, `VOLUME_SET:${clamped}`);
}

// Kiosk: report the running amount so the client PC can display it live (opcode 0x06 -> server relays 0x52)
function sendInsertAmountToPC(targetClient, amount) {
    if (!targetClient) return false;
    return sendCoinslotFrame(0x06, { TargetClient: targetClient, Amount: parseInt(amount, 10) || 0 });
}

// Kiosk locked -> tell the server to free the coinslot and close that PC's Insert Coin modal (opcode 0x05)
function sendCloseModalToPC(targetClient) {
    if (!targetClient) return false;
    return sendCoinslotFrame(0x05, { TargetClient: targetClient });
}

// WebSocket Connection - Kiosk coinslot channel (kiosk page only)
function connectCoinslotWebSocket() {
    if (!isKioskPage()) return;
    if (coinslotWsRemoteMessaging && (coinslotWsRemoteMessaging.readyState === WebSocket.OPEN || coinslotWsRemoteMessaging.readyState === WebSocket.CONNECTING)) {
        return;
    }

    const endpoint = buildWsUrl('/ws/coinslot');
    const ws = new WebSocket(endpoint);
    ws.binaryType = 'arraybuffer';
    coinslotWsRemoteMessaging = ws;

    ws.onopen = function () {
        console.log("[Coinslot WS] Connected to server. Re-registering board status...");
        lastKioskReadySent = null;

        // Force an immediate re-sync of the kiosk ready state upon reconnection
        sendKioskStatus(kioskReady, true);
        lastKioskBusySent = null;
        sendKioskBusy(kioskBusy, true, kioskBusyTarget);
    };

    ws.onmessage = function (event) {
        if (!(event.data instanceof ArrayBuffer)) return;
        const bytes = new Uint8Array(event.data);
        const type = bytes[0];
        if (type !== 0x04 && type !== 0x05 && type !== 0x07) return;

        try {
            const data = JSON.parse(textDecoderRemoteMessaging.decode(bytes.subarray(1)));
            const clientName = data.ClientName || data.clientName;
            if (!clientName) return;

            if (type === 0x04) {
                if (typeof autoSelectClientInCarousel === 'function') autoSelectClientInCarousel(clientName);
            } else if (type === 0x05) {
                lockKioskForClient(clientName);
            } else if (type === 0x07) {
                if (typeof forceProcessCreditOnKiosk === 'function') {
                    forceProcessCreditOnKiosk(clientName);
                }
            }
        } catch (e) {
            console.error('Error parsing coinslot WebSocket message', e);
        }
    };

    ws.onclose = function () {
        console.warn("[Coinslot WS] Connection lost. Attempting reconnect in 3s...");
        if (coinslotWsRemoteMessaging === ws) coinslotWsRemoteMessaging = null;
        lastKioskReadySent = null;
        lastKioskBusySent = null;
        if (typeof updateBoardStatus === 'function') {
            kioskReady = false;
        }
        setTimeout(connectCoinslotWebSocket, 3000);
    };
}
// WebSocket Connection - Global Browser Inbound
function connectGlobalBrowserWebSocket() {
    if (browserWsRemoteMessaging && (browserWsRemoteMessaging.readyState === WebSocket.OPEN || browserWsRemoteMessaging.readyState === WebSocket.CONNECTING)) {
        return;
    }

    const endpoint = buildWsUrl('/ws/browser');
    browserWsRemoteMessaging = new WebSocket(endpoint);
    browserWsRemoteMessaging.binaryType = 'arraybuffer';

    browserWsRemoteMessaging.onmessage = function (event) {
        if (!(event.data instanceof ArrayBuffer)) return;
        const bytes = new Uint8Array(event.data);
        const type = bytes[0];

        if (type === 0x12) {
            try {
                const data = JSON.parse(textDecoderRemoteMessaging.decode(bytes.subarray(1)));

                const clientName = data.ClientName || data.clientName || data.TargetClient || data.targetClient;
                const chatMessage = data.ChatMessage || data.chatMessage || data.Message || data.message;

                if (clientName) {
                    connectedWsClientsSet.add(String(clientName).trim().toUpperCase());
                    notifyWsClientStatusChange();
                }

                if (clientName && typeof chatMessage === 'string' && chatMessage.trim() !== '') {
                    // Fetch notifications and request sound playback if count > 0
                    setTimeout(() => {
                        fetchAndRenderNotifications(true);
                    }, 300);
                }
            } catch (e) {
                console.error("Error parsing real-time message notification", e);
            }
        }
    };

    browserWsRemoteMessaging.onclose = function () {
        setTimeout(connectGlobalBrowserWebSocket, 3000);
    };
}

function playNotificationSound() {
    try {
        const audioCtx = new (window.AudioContext || window.webkitAudioContext)();
        const now = audioCtx.currentTime;

        const playTone = (startFreq, endFreq, startTime, duration, peakGain = 0.14) => {
            const osc = audioCtx.createOscillator();
            const gain = audioCtx.createGain();

            osc.type = 'sine';

            // Quick upward pitch bend at the start of each note
            osc.frequency.setValueAtTime(startFreq, startTime);
            osc.frequency.exponentialRampToValueAtTime(endFreq, startTime + 0.045);

            // Longer, smoother envelope with a gentle fade-out tail
            gain.gain.setValueAtTime(0.0001, startTime);
            gain.gain.linearRampToValueAtTime(peakGain, startTime + 0.015);
            gain.gain.exponentialRampToValueAtTime(0.0001, startTime + duration);

            osc.connect(gain);
            gain.connect(audioCtx.destination);

            osc.start(startTime);
            osc.stop(startTime + duration + 0.02);
        };

        // Extended three-note rising chime (~1.1s total)
        playTone(680, 784, now, 0.35, 0.13);            // Note 1: G5-ish bubble
        playTone(880, 987.77, now + 0.22, 0.42, 0.14);  // Note 2: B5-ish lift
        playTone(1174.66, 1318.5, now + 0.46, 0.65, 0.12); // Note 3: long E6-ish tail

    } catch (e) {
        console.error("Audio playback failed:", e);
    }
}

function toggleNotifDropdown(show) {
    const dropdown = document.getElementById('notifDropdown');
    if (!dropdown) return;

    if (show === undefined) {
        dropdown.classList.toggle('show');
    } else if (show) {
        dropdown.classList.add('show');
    } else {
        dropdown.classList.remove('show');
    }
}

function escapeHtml(str) {
    return str ? String(str).replace(/[&<>"']/g, s => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[s])) : '';
}

// Bind Bell Button Events
function bindNotificationEvents() {
    const bellBtn = document.getElementById('notifBellBtn');
    if (bellBtn && !bellBtn.dataset.bound) {
        bellBtn.dataset.bound = 'true';
        bellBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            toggleNotifDropdown();
        });
    }

    const clearBtn = document.getElementById('clearNotifsBtn');
    if (clearBtn && !clearBtn.dataset.bound) {
        clearBtn.dataset.bound = 'true';
        clearBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            clearAllChatNotifications();
        });
    }
}

// Global Document Listeners
document.addEventListener('click', (e) => {
    const wrapper = document.getElementById('notificationWrapper');
    if (wrapper && !wrapper.contains(e.target)) {
        toggleNotifDropdown(false);
    }
});

// Initialization Logic
function initRemoteMessaging() {
    connectServerWebSocket();
    connectGlobalBrowserWebSocket();
    connectCoinslotWebSocket();
    bindNotificationEvents();

    fetchAndRenderNotifications();
    fetchOnlineWsClients();

    if (!onlineClientsPollTimer) {
        onlineClientsPollTimer = setInterval(fetchOnlineWsClients, 3000);
    }
}

if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initRemoteMessaging);
} else {
    initRemoteMessaging();
}

// Handle ASP.NET AJAX UpdatePanel postbacks across forms
if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(() => {
        bindNotificationEvents();
        fetchOnlineWsClients();
    });
}