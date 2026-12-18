let serialPort = null;
let serialWriter = null;
let serialQueue = Promise.resolve();
let serialReader = null;

// CHANGED: baud rate used when a board has no baudRate of its own below.
const DEFAULT_BAUD_RATE = 9600;

// Common USB Vendor IDs (hex) for auto-matching boards via port.getInfo()
// CHANGED: baudRate per board - must match Serial.begin(...) in that board's sketch.
const BOARD_VENDOR_MATCHERS = [
    { name: 'Pico', vendorIds: [0x2E8A], baudRate: 9600 },
    { name: 'Arduino', vendorIds: [0x2341, 0x2A03, 0x1B4F, 0x1A86], baudRate: 9600 },
    // CHANGED: ESP32/ESP8266 (CP210x 0x10C4, native USB 0x303A), FTDI (0x0403), Prolific PL2303 (0x067B).
    // Must match the vendor IDs in SERIAL_JSON of kiosk-mode.bat.
    { name: 'ESP32', vendorIds: [0x10C4, 0x303A], baudRate: 115200 },
    { name: 'FTDI', vendorIds: [0x0403], baudRate: 9600 },
    { name: 'Prolific', vendorIds: [0x067B], baudRate: 9600 }
];

function getBoardName(port) {
    if (!port || typeof port.getInfo !== 'function') return 'SERIAL PORT';
    const { usbVendorId, usbProductId } = port.getInfo();
    if (!usbVendorId && !usbProductId) return 'SERIAL PORT';

    for (const entry of BOARD_VENDOR_MATCHERS) {
        if (usbVendorId && entry.vendorIds.includes(usbVendorId)) {
            return entry.name;
        }
    }

    const vid = usbVendorId ? usbVendorId.toString(16).toUpperCase().padStart(4, '0') : '????';
    const pid = usbVendorId && usbProductId ? usbProductId.toString(16).toUpperCase().padStart(4, '0') : '????';
    return `USB ${vid}:${pid}`;
}

// CHANGED: new helper - true when the port is an Arduino or Pico from BOARD_VENDOR_MATCHERS.
function isBoardPort(port) {
    if (!port || typeof port.getInfo !== 'function') return false;
    const { usbVendorId } = port.getInfo();
    return !!usbVendorId && BOARD_VENDOR_MATCHERS.some(entry => entry.vendorIds.includes(usbVendorId));
}

// CHANGED: new helper - filters for the port picker so it only lists Arduino/Pico boards.
function getBoardPortFilters() {
    const filters = [];
    for (const entry of BOARD_VENDOR_MATCHERS) {
        for (const vid of entry.vendorIds) {
            filters.push({ usbVendorId: vid });
        }
    }
    return filters;
}

// CHANGED: new helper - baud rate for the connected board (falls back to DEFAULT_BAUD_RATE).
function getBoardBaudRate(port) {
    if (!port || typeof port.getInfo !== 'function') return DEFAULT_BAUD_RATE;
    const { usbVendorId } = port.getInfo();
    const entry = BOARD_VENDOR_MATCHERS.find(e => usbVendorId && e.vendorIds.includes(usbVendorId));
    return (entry && entry.baudRate) || DEFAULT_BAUD_RATE;
}

function findMatchingSerialPort(ports) {
    if (!Array.isArray(ports) || ports.length === 0) return null;

    for (const entry of BOARD_VENDOR_MATCHERS) {
        const match = ports.find(p => {
            if (!p || typeof p.getInfo !== 'function') return false;
            const { usbVendorId } = p.getInfo();
            return usbVendorId && entry.vendorIds.includes(usbVendorId);
        });
        if (match) return match;
    }

    return ports[0];
}

function updateBoardStatus(isConnected, portName = "SERIAL PORT") {
    // Report board state to the server so clients can't insert coins when the kiosk can't accept them.
    if (typeof sendKioskStatus === 'function') sendKioskStatus(isConnected);

    const indicator = document.getElementById('boardStatusIndicator');
    if (!indicator) return;
    if (isConnected) {
        indicator.className = 'board-status connected';
        indicator.innerText = `BOARD CONNECTED - ${portName}`;
    } else {
        indicator.className = 'board-status disconnected';
        indicator.innerText = 'BOARD DISCONNECTED';
    }
}

async function readSerialLoop(port) {
    if (serialReader || !port.readable) return;
    const decoder = new TextDecoder();
    let buffer = '';
    const reader = port.readable.getReader();
    serialReader = reader;
    try {
        while (true) {
            if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) break;
            const { value, done } = await reader.read();
            if (done) break;
            if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) break;
            buffer += decoder.decode(value, { stream: true });
            let idx;
            while ((idx = buffer.indexOf('\n')) >= 0) {
                const line = buffer.slice(0, idx).replace(/\r$/, '').trim();
                buffer = buffer.slice(idx + 1);
                if (line) {
                    try { handleArduinoLine(line); } catch (e) { console.error(e); }
                }
            }
            if (buffer.length > 4000) buffer = '';
        }
    } catch (e) {
        console.warn('Serial read stopped:', e);
    } finally {
        try { reader.releaseLock(); } catch (e) { }
        if (serialReader === reader) serialReader = null;
    }
}

async function openSerial(allowPrompt) {
    if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) {
        updateBoardStatus(false);
        return false;
    }
    if (!('serial' in navigator)) {
        console.error('Web Serial not available.');
        updateBoardStatus(false);
        return false;
    }
    if (serialWriter) {
        updateBoardStatus(true, getBoardName(serialPort));
        return true;
    }

    if (!serialPort) {
        try {
            const ports = await navigator.serial.getPorts();
            serialPort = findMatchingSerialPort(ports);
            if (!serialPort && allowPrompt) {
                // CHANGED: picker only shows Arduino/Pico boards; the choice is remembered.
                serialPort = await navigator.serial.requestPort({ filters: getBoardPortFilters() });
            }
        } catch (err) {
            console.warn('Error getting serial ports:', err);
        }
        if (!serialPort) {
            updateBoardStatus(false);
            return false;
        }
    }

    try {
        if (!serialPort.writable) {
            await serialPort.open({ baudRate: getBoardBaudRate(serialPort) }); // CHANGED: per-board baud rate
        }
        serialWriter = serialPort.writable.getWriter();
        readSerialLoop(serialPort);
        updateBoardStatus(true, getBoardName(serialPort));
        return true;
    } catch (err) {
        console.error('Failed to open serial port:', err);
        serialPort = null;
        serialWriter = null;
        updateBoardStatus(false);
        if (typeof showPressAnyKey === 'function') {
            showPressAnyKey();
        }
        return false;
    }
}

function serialTask(task) {
    serialQueue = serialQueue.then(async () => {
        try {
            await task();
        } catch (err) {
            console.error('Serial error:', err);
            try { if (serialWriter) serialWriter.releaseLock(); } catch (e) { }
            try { if (serialReader) await serialReader.cancel(); } catch (e) { }
            await new Promise(r => setTimeout(r, 50));
            try { if (serialPort) await serialPort.close(); } catch (e) { }
            serialWriter = null;
            serialPort = null;
            updateBoardStatus(false);
            if (!(window.BNetTabGuard && window.BNetTabGuard.isBlocked()) && typeof showPressAnyKey === 'function') {
                showPressAnyKey();
            }
        }
    });
}

async function releaseSerialPort() {
    try {
        if (serialWriter) {
            try { await serialWriter.close(); } catch (e) { }
            try { serialWriter.releaseLock(); } catch (e) { }
            serialWriter = null;
        }
    } catch (e) { }

    try {
        if (serialReader) {
            try { await serialReader.cancel(); } catch (e) { }
            try { serialReader.releaseLock(); } catch (e) { }
            serialReader = null;
        }
    } catch (e) { }

    try {
        if (serialPort) {
            await serialPort.close();
        }
    } catch (e) { }

    serialPort = null;
    updateBoardStatus(false);
}

async function sendSerialCommand(command) {
    if (typeof command !== 'string' || command.length === 0) {
        console.warn('sendSerialCommand: invalid command', command);
        return false;
    }

    if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) {
        return false;
    }

    console.log('sendSerialCommand:', command);

    try {
        const sent = await serialTask(async () => {
            if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) {
                return false;
            }

            const isOpen = await openSerial(false);
            if (!isOpen || !serialWriter) {
                return false;
            }

            const payload = new TextEncoder().encode(command);
            await serialWriter.write(payload);
            return true;
        });

        if (sent) {
            if (command === 'L') {
                updateLockIndicator(true);
            } else if (command === 'U') {
                updateLockIndicator(false);
            }
        }

        return Boolean(sent);
    } catch (err) {
        console.error('sendSerialCommand failed:', err);
        return false;
    }
}

const LOCK_WHILE_MODAL_OPEN = false;
const CHANGER_IGNORES_PC_LOCK = true;

function isOpenTimeClient(client) {
    if (!client) return false;
    const endStr = client.TimeEnd ?? client.timeEnd ?? '';
    return !endStr || String(endStr).includes('9999') || String(endStr).trim() === '';
}

function shouldLock(filteredClientData, selectedIndex, clientData, changerDispensing, isModalOpen) {
    if (isPressAnyKeyVisible()) return true;
    if (changerDispensing) return true;
    if (LOCK_WHILE_MODAL_OPEN && isModalOpen()) return true;

    if (filteredClientData && filteredClientData.length > 0 && selectedIndex >= 0 && selectedIndex < filteredClientData.length) {
        const selectedClient = filteredClientData[selectedIndex];
        if (!selectedClient) return true;
        if (selectedClient.isCoinChanger && CHANGER_IGNORES_PC_LOCK) return false;
        const status = getClientStatus(selectedClient);

        if (status === "Offline" || status === "Administrator" || status === "Paused") {
            return true;
        }
        if (status === "Occupied" && isOpenTimeClient(selectedClient)) {
            return true;
        }
        return false;
    }

    const hasValidPc = clientData.some(c => {
        const st = getClientStatus(c);
        return st === "Available" || st === "Occupied";
    });

    return !hasValidPc;
}

function updateLockIndicator(isLocked) {
    const el = document.getElementById('lockStatusIndicator');
    if (!el) return;
    const lockedState = !!isLocked;
    el.className = lockedState ? 'lock-status locked' : 'lock-status unlocked';
    el.innerHTML = lockedState
        ? '<i class="fas fa-lock"></i><span>LOCKED</span>'
        : '<i class="fas fa-unlock"></i><span>UNLOCKED</span>';
}

function syncArduinoState(filteredClientData, selectedIndex, clientData, changerDispensing, isModalOpen) {
    if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) return;
    const shouldBeLocked = shouldLock(filteredClientData, selectedIndex, clientData, changerDispensing, isModalOpen);
    sendSerialCommand(shouldBeLocked ? 'L' : 'U');

    // Only close the client's Insert Coin modal when no kiosk insert/dispense modal is actively running.
    if (shouldBeLocked && !changerDispensing && !(typeof isModalOpen === 'function' && isModalOpen()) && typeof closeInsertCoinModalOnClient === 'function') {
        closeInsertCoinModalOnClient();
    }
}

if ('serial' in navigator) {
    // CHANGED: receives the event so it can ignore other serial devices.
    navigator.serial.addEventListener('disconnect', (e) => {
        // CHANGED: only reset when the board we are using is unplugged.
        if (serialPort && e.target !== serialPort) return;
        serialWriter = null;
        serialPort = null;
        updateBoardStatus(false);
        if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) return;
        if (typeof showPressAnyKey === 'function') {
            showPressAnyKey();
        }
    });
    // CHANGED: receives the event so it can ignore other serial devices.
    navigator.serial.addEventListener('connect', (e) => {
        if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) return;
        // CHANGED: only react when an Arduino/Pico is plugged in.
        if (!isBoardPort(e.target)) return;
        // Re-open the board and re-sync lock state; openSerial() reports the real status.
        syncArduinoState(filteredClientData, selectedIndex, clientData, changerDispensing, isModalOpen);
    });

    // CHANGED: auto-select the already-permitted board as soon as the page loads (no picker).
    window.addEventListener('load', () => {
        if (window.BNetTabGuard && window.BNetTabGuard.isBlocked()) return;
        serialTask(async () => { await openSerial(false); });
    });
}