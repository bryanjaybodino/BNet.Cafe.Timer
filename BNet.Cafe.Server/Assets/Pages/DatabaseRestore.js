let dbRestorePollTimer = null;
let lastKnownRestoreStatus = 'Idle';

document.addEventListener('DOMContentLoaded', function () {
    pollDbRestoreStatus(false);
});

function onDbRestoreFileSelected(input) {
    var fileNameEl = document.getElementById('dbRestoreFileName');
    if (input && input.files && input.files.length > 0) {
        if (fileNameEl) {
            fileNameEl.innerText = input.files[0].name;
        }
    } else if (fileNameEl) {
        fileNameEl.innerText = '-';
    }
}

function startDbRestore() {
    var fileInput = document.getElementById('dbRestoreFileInput');
    if (!fileInput || !fileInput.files || fileInput.files.length === 0) {
        setRestoreError('Please select a .sql file first.');
        return;
    }

    var file = fileInput.files[0];
    if (!file.name.toLowerCase().endsWith('.sql')) {
        setRestoreError('Only .sql backup files are supported.');
        return;
    }

    if (typeof showDbRestoreConfirmModal === 'function') {
        showDbRestoreConfirmModal(file.name);
    } else {
        executeDbRestore();
    }
}

function executeDbRestore() {
    var fileInput = document.getElementById('dbRestoreFileInput');
    if (!fileInput || !fileInput.files || fileInput.files.length === 0) {
        setRestoreError('Please select a .sql file first.');
        return;
    }

    var file = fileInput.files[0];
    if (!file.name.toLowerCase().endsWith('.sql')) {
        setRestoreError('Only .sql backup files are supported.');
        return;
    }

    var btn = document.getElementById('dbRestoreStartBtn');
    var chooseBtn = document.getElementById('dbRestoreChooseBtn');
    if (btn) {
        btn.disabled = true;
        btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Restoring...';
    }
    if (chooseBtn) {
        chooseBtn.disabled = true;
    }

    var formData = new FormData();
    formData.append('sqlFile', file, file.name);

    var endpoint = /\.aspx$/i.test(window.location.pathname)
        ? window.location.pathname.replace(/[^\/]+\.aspx$/i, 'Ashx/DatabaseRestoreHandler.ashx?action=start')
        : window.location.pathname.replace(/[^\/]+$/i, 'Ashx/DatabaseRestoreHandler.ashx?action=start');

    fetch(endpoint, {
        method: 'POST',
        body: formData
    })
        .then(function (res) { return res.json(); })
        .then(function (payload) {
            if (payload && payload.success && payload.data) {
                lastKnownRestoreStatus = payload.data.status || 'Running';
                renderDbRestoreState(payload.data);
                startDbRestorePolling();
            } else {
                setRestoreError(payload && payload.message ? payload.message : 'Unable to start restore.');
            }
        })
        .catch(function (err) {
            setRestoreError('Request error: ' + err.message);
        });
}

function startDbRestorePolling() {
    stopDbRestorePolling();
    pollDbRestoreStatus(true);
    dbRestorePollTimer = setInterval(function () {
        pollDbRestoreStatus(true);
    }, 150);
}

function stopDbRestorePolling() {
    if (dbRestorePollTimer) {
        clearInterval(dbRestorePollTimer);
        dbRestorePollTimer = null;
    }
}

function pollDbRestoreStatus(isAutoPoll) {
    var endpoint = /\.aspx$/i.test(window.location.pathname)
        ? window.location.pathname.replace(/[^\/]+\.aspx$/i, 'Ashx/DatabaseRestoreHandler.ashx?action=status&_=' + Date.now())
        : window.location.pathname.replace(/[^\/]+$/i, 'Ashx/DatabaseRestoreHandler.ashx?action=status&_=' + Date.now());

    fetch(endpoint)
        .then(function (res) { return res.json(); })
        .then(function (payload) {
            if (!payload || !payload.success || !payload.data) return;
            renderDbRestoreState(payload.data);

            var currentStatus = payload.data.status;
            if (currentStatus === 'Running') {
                lastKnownRestoreStatus = 'Running';
                if (!isAutoPoll) startDbRestorePolling();
            } else {
                stopDbRestorePolling();
                if (lastKnownRestoreStatus === 'Running' && currentStatus === 'Completed') {
                    if (typeof showDbRestoreCompleteModal === 'function') {
                        showDbRestoreCompleteModal(payload.data);
                    }
                }
                lastKnownRestoreStatus = currentStatus;
            }
        })
        .catch(function () {
            // Ignore transient network hiccups while polling
        });
}

function renderDbRestoreState(d) {
    var pct = Math.max(0, Math.min(100, parseInt(d.percentComplete || 0, 10)));
    var idx = parseInt(d.statementIndex || 0, 10);
    var total = parseInt(d.totalStatements || 0, 10);
    var status = d.status || 'Idle';

    document.getElementById('dbRestoreCurrentStep').innerText = d.currentStep || '-';
    document.getElementById('dbRestoreCounter').innerText = idx + ' / ' + total;
    document.getElementById('dbRestorePercentLabel').innerText = pct + '%';
    document.getElementById('dbRestorePercentText').innerText = pct + '%';
    document.getElementById('dbRestoreProgressBar').style.width = pct + '%';

    if (d.fileName) {
        document.getElementById('dbRestoreFileName').innerText = d.fileName;
    }

    document.getElementById('dbRestoreStatusMessage').innerText = d.message || '';

    var badge = document.getElementById('dbRestoreStatusBadge');
    badge.innerText = status;
    badge.className = 'bnet-badge-status ' + (
        status === 'Running' ? 'yellow' :
            status === 'Completed' ? 'green' :
                status === 'Failed' ? 'red' : 'gray'
    );

    var btn = document.getElementById('dbRestoreStartBtn');
    var chooseBtn = document.getElementById('dbRestoreChooseBtn');
    if (status === 'Running') {
        if (btn) {
            btn.disabled = true;
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Restoring...';
        }
        if (chooseBtn) {
            chooseBtn.disabled = true;
        }
    } else {
        if (btn) {
            btn.disabled = false;
            btn.innerHTML = '<i class="fa-solid fa-upload"></i> Start Restore';
        }
        if (chooseBtn) {
            chooseBtn.disabled = false;
        }
    }
}

function setRestoreError(msg) {
    stopDbRestorePolling();
    document.getElementById('dbRestoreStatusMessage').innerText = msg;
    var badge = document.getElementById('dbRestoreStatusBadge');
    badge.innerText = 'Failed';
    badge.className = 'bnet-badge-status red';

    var btn = document.getElementById('dbRestoreStartBtn');
    var chooseBtn = document.getElementById('dbRestoreChooseBtn');
    if (btn) {
        btn.disabled = false;
        btn.innerHTML = '<i class="fa-solid fa-upload"></i> Start Restore';
    }
    if (chooseBtn) {
        chooseBtn.disabled = false;
    }
}