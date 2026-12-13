function getClientStatus(client) {
    if (!client) return "Offline";
    const status = client.status || client.Status;
    if (status) return status;
    return "Available";
}

function getUserType(client) {
    const raw = client.userType || client.UserType || client.memberType || client.accountType || '';
    const t = String(raw).trim();
    if (/vip/i.test(t)) return { text: 'VIP', cls: 'vip', colorClass: 'vip-gold', userClass: 'user-vip' };
    if (t && !/guest/i.test(t)) {
        const isMem = /member/i.test(t);
        return { text: isMem ? 'MEMBER' : t.toUpperCase(), cls: 'member', colorClass: 'member-sky', userClass: 'user-member' };
    }
    return { text: 'GUEST', cls: 'guest', colorClass: 'guest-indigo', userClass: 'user-guest' };
}

function isClientPaused(client) {
    if (!client) return false;
    const raw = client.isPaused ?? client.IsPaused;
    return raw === true || String(raw).toUpperCase() === 'TRUE';
}

function buildAttractCard(client, index) {
    const status = getClientStatus(client);
    const paused = status === 'Paused' || isClientPaused(client);
    const running = (status === 'Occupied' && !paused);

    let theme = paused ? 'theme-orange'
        : status === 'Administrator' ? 'theme-purple'
            : status === 'Available' ? 'theme-green' : 'theme-gray';

    let pillText = paused ? 'PAUSED'
        : status === 'Administrator' ? 'ADMINISTRATOR'
            : status === 'Available' ? 'AVAILABLE' : 'OFFLINE';

    let pillCls = paused ? 'pill-paused'
        : status === 'Administrator' ? 'pill-admin'
            : status === 'Available' ? 'pill-available' : 'pill-offline';

    let colorThemeClass = '';

    if (status === 'Occupied' || paused) {
        const user = getUserType(client);
        const statusLabel = paused ? ' · PAUSED' : '';
        pillText = `${user.text}${statusLabel}`;
        pillCls = paused ? 'pill-paused' : user.userClass;

        if (user.cls === 'vip') {
            theme = paused ? 'theme-orange vip-gold' : 'theme-red vip-gold';
            colorThemeClass = 'vip-gold';
        } else if (user.cls === 'guest') {
            theme = paused ? 'theme-orange guest-indigo' : 'theme-red guest-indigo';
            colorThemeClass = 'guest-indigo';
        } else {
            theme = paused ? 'theme-orange member-sky' : 'theme-red member-sky';
            colorThemeClass = 'member-sky';
        }
    }

    const name = client.ClientName || client.clientName || `PC-${String(index + 1).padStart(2, '0')}`;
    const rawEnd = client.TimeEnd ?? client.timeEnd ?? '';
    const rawStart = client.TimeStart ?? client.timeStart ?? '';
    const endAttr = running ? escapeHtml(rawEnd) : '';
    const startAttr = running ? escapeHtml(rawStart) : '';

    let timeLabelText = '<i class="far fa-clock"></i> TIME';
    if (paused) timeLabelText = '<i class="fas fa-pause-circle"></i> SESSION PAUSED';
    else if (status === 'Administrator') timeLabelText = '<i class="fas fa-user-shield"></i> IN USE BY ADMIN';

    return `
        <div class="atc-wrap ${theme} ${colorThemeClass}">
          <div class="atc"><div class="atc-in">
            <div class="atc-top">
              <div class="atc-pill ${pillCls}">${pillText}</div>
              <div class="atc-identity">
                <i class="fas fa-desktop"></i>
                <div class="atc-name">${escapeHtml(name)}</div>
              </div>
            </div>
            <div class="atc-time">
              <div class="atc-label">${timeLabelText}</div>
              <div class="atc-digits" data-end="${endAttr}" data-start="${startAttr}" data-running="${running ? 1 : 0}"></div>
              <div class="atc-units"><span>Hour</span><span>|</span><span>Minutes</span><span>|</span><span>Seconds</span></div>
            </div>
          </div></div>
        </div>`;
}

function renderAttractGrid(clientData) {
    const grid = document.getElementById('attractGrid');
    if (!grid) return;

    const list = clientData.slice().sort((a, b) =>
        (a.ClientName || a.clientName || '').localeCompare(b.ClientName || b.clientName || '', undefined, { numeric: true, sensitivity: 'base' }));

    const count = list.length;
    if (count === 0) {
        grid.innerHTML = '';
        return;
    }

    let cols = 4;
    if (count <= 4) {
        cols = count;
    } else {
        const screenAspect = window.innerWidth / Math.max(1, window.innerHeight);
        cols = Math.ceil(Math.sqrt(count * screenAspect * 0.7));
        cols = Math.max(2, Math.min(cols, count));
    }

    grid.style.setProperty('--cols', cols);
    grid.innerHTML = list.map(buildAttractCard).join('');
    tickAttractTimes();
}

function computeAttractSeconds(el) {
    const endStr = el.dataset.end || '';
    const startStr = el.dataset.start || '';
    const isOpenTime = !endStr || String(endStr).includes('9999-12-31') || String(endStr).trim() === '';

    if (isOpenTime) {
        if (!startStr) return 0;
        const startMs = Date.parse(String(startStr).replace(" ", "T"));
        if (isNaN(startMs)) return 0;
        return Math.max(0, Math.floor((getServerNow() - startMs) / 1000));
    }

    return getRemainingSeconds({ TimeEnd: endStr });
}

function tickAttractTimes() {
    document.querySelectorAll('#attractGrid .atc-digits').forEach(el => {
        let html;
        if (el.dataset.running !== '1') {
            html = '<span>00</span><span class="sep">:</span><span>00</span><span class="sep">:</span><span>00</span>';
        } else {
            const endStr = el.dataset.end || '';
            const isOpenTime = !endStr || String(endStr).includes('9999-12-31') || String(endStr).trim() === '';

            if (!el.dataset.initSec) {
                const initVal = computeAttractSeconds(el);
                el.dataset.initSec = initVal === null ? 'inf' : String(initVal);
                el.dataset.anchorPerf = String(performance.now());
            }

            if (el.dataset.initSec === 'inf') {
                html = '<span class="inf">&infin;</span>';
            } else {
                const baseSec = Number(el.dataset.initSec) || 0;
                const elapsedSec = Math.max(0, Math.floor((performance.now() - (Number(el.dataset.anchorPerf) || performance.now())) / 1000));
                const secs = isOpenTime ? (baseSec + elapsedSec) : Math.max(0, baseSec - elapsedSec);
                const p = n => String(n).padStart(2, '0');
                html = `<span>${p(Math.floor(secs / 3600))}</span><span class="sep">:</span>` +
                    `<span>${p(Math.floor((secs % 3600) / 60))}</span><span class="sep">:</span>` +
                    `<span>${p(secs % 60)}</span>`;
            }
        }
        if (el.innerHTML !== html) el.innerHTML = html;
    });
}

setInterval(() => { if (isPressAnyKeyVisible()) tickAttractTimes(); }, 1000);