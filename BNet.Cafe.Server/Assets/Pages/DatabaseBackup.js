let dbBackupPollTimer = null;
let lastKnownBackupStatus = 'Idle';

document.addEventListener('DOMContentLoaded', function () {
    pollDbBackupStatus(false);
});

function startDbBackup() {
    var btn = document.getElementById('dbBackupStartBtn');
    if (btn) {
        btn.disabled = true;
        btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Starting...';
    }

    var endpoint = /\.aspx$/i.test(window.location.pathname)
        ? window.location.pathname.replace(/[^\/]+\.aspx$/i, 'Ashx/DatabaseBackupHandler.ashx?action=start')
        : window.location.pathname.replace(/[^\/]+$/i, 'Ashx/DatabaseBackupHandler.ashx?action=start');

    fetch(endpoint, { method: 'POST' })
        .then(function (res) { return res.json(); })
        .then(function (payload) {
            if (payload && payload.success && payload.data) {
                lastKnownBackupStatus = payload.data.status || 'Running';
                renderDbBackupState(payload.data);
                startDbBackupPolling();
            } else {
                setBackupError(payload && payload.message ? payload.message : 'Unable to start backup.');
            }
        })
        .catch(function (err) {
            setBackupError('Request error: ' + err.message);
        });
}

function startDbBackupPolling() {
    stopDbBackupPolling();
    pollDbBackupStatus(true);
    dbBackupPollTimer = setInterval(function () {
        pollDbBackupStatus(true);
    }, 150);
}

function stopDbBackupPolling() {
    if (dbBackupPollTimer) {
        clearInterval(dbBackupPollTimer);
        dbBackupPollTimer = null;
    }
}

function pollDbBackupStatus(isAutoPoll) {
    fetch('Ashx/DatabaseBackupHandler.ashx?action=status&_=' + Date.now())
        .then(function (res) { return res.json(); })
        .then(function (payload) {
            if (!payload || !payload.success || !payload.data) return;
            renderDbBackupState(payload.data);

            var currentStatus = payload.data.status;
            if (currentStatus === 'Running') {
                lastKnownBackupStatus = 'Running';
                if (!isAutoPoll) startDbBackupPolling();
            } else {
                stopDbBackupPolling();
                if (lastKnownBackupStatus === 'Running' && currentStatus === 'Completed') {
                    triggerBackupTableRefresh();
                    if (typeof showDbBackupCompleteModal === 'function') {
                        showDbBackupCompleteModal(payload.data);
                    }
                }
                lastKnownBackupStatus = currentStatus;
            }
        })
        .catch(function () {
            // Ignore transient network hiccups while polling
        });
}

function triggerBackupTableRefresh() {
    var refreshLink = document.querySelector('[id$="LinkButton_Refresh"]');
    if (refreshLink) {
        refreshLink.click();
    }
}

function renderDbBackupState(d) {
    var pct = Math.max(0, Math.min(100, parseInt(d.percentComplete || 0, 10)));
    var idx = parseInt(d.tableIndex || 0, 10);
    var total = parseInt(d.totalTables || 0, 10);
    var status = d.status || 'Idle';

    document.getElementById('dbBackupCurrentTable').innerText = d.currentTable || '-';
    document.getElementById('dbBackupCounter').innerText = idx + ' / ' + total;
    document.getElementById('dbBackupPercentLabel').innerText = pct + '%';
    document.getElementById('dbBackupPercentText').innerText = pct + '%';
    document.getElementById('dbBackupProgressBar').style.width = pct + '%';
    document.getElementById('dbBackupFileName').innerText = d.fileName || '-';
    document.getElementById('dbBackupStatusMessage').innerText = d.message || '';

    var badge = document.getElementById('dbBackupStatusBadge');
    badge.innerText = status;
    badge.className = 'bnet-badge-status ' + (
        status === 'Running' ? 'yellow' :
            status === 'Completed' ? 'green' :
                status === 'Failed' ? 'red' : 'gray'
    );

    var btn = document.getElementById('dbBackupStartBtn');
    if (status === 'Running') {
        btn.disabled = true;
        btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Backing up...';
    } else {
        btn.disabled = false;
        btn.innerHTML = '<i class="fa-solid fa-play"></i> Start Backup';
    }
}

function setBackupError(msg) {
    stopDbBackupPolling();
    document.getElementById('dbBackupStatusMessage').innerText = msg;
    var badge = document.getElementById('dbBackupStatusBadge');
    badge.innerText = 'Failed';
    badge.className = 'bnet-badge-status red';

    var btn = document.getElementById('dbBackupStartBtn');
    if (btn) {
        btn.disabled = false;
        btn.innerHTML = '<i class="fa-solid fa-play"></i> Start Backup';
    }
}