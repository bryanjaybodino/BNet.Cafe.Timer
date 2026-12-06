'use strict';

// =============================================================================
// Global-safe Horizontal Bar Chart Factory (avoids ScriptResource.axd scope issues)
// =============================================================================
function ensureHorizontalBarChartClass() {
    if (typeof window.BNetHorizontalBarChart === 'function') {
        return window.BNetHorizontalBarChart;
    }
    if (typeof BNetBaseChart !== 'function') {
        return null;
    }

    class BNetHorizontalBarChart extends BNetBaseChart {
        constructor(options) {
            super(options);
            this.viewBox = options.viewBox || "0 0 600 180";
            this.width = options.width || 600;
            this.height = options.height || 180;
            this.labelKey = options.labelKey || 'label';
            this.valueKey = options.valueKey || 'value';
            this.barColor = options.barColor || "var(--secondary)";
            this.unitLabel = options.unitLabel || "%";
            this.maxValue = options.maxValue || 100;
            this.render();
        }

        render() {
            this.initSVG();
            const vk = this.valueKey, lk = this.labelKey;
            if (!this.data.length) {
                this.renderEmpty(this.width, this.height);
                return;
            }

            const p = { top: 6, right: 44, bottom: 6, left: 74 };
            const n = this.data.length;
            const innerW = Math.max(80, this.width - p.left - p.right);
            const innerH = Math.max(54, this.height - p.top - p.bottom);
            const rowH = innerH / n;
            const barH = Math.max(10, Math.min(20, rowH * 0.62));
            const maxVal = Math.max(this.maxValue, ...this.data.map(d => d[vk] || 0));

            this.data.forEach((item, i) => {
                const val = Math.max(0, item[vk] || 0);
                const y = p.top + i * rowH + (rowH - barH) / 2;
                const barW = Math.max(2, (val / maxVal) * innerW);

                this.el("rect", {
                    x: p.left, y, width: innerW, height: barH, rx: barH / 2,
                    fill: "var(--bg-light-tertiary)"
                });

                const fill = val >= 85 ? "var(--danger, #ef4444)"
                    : val >= 65 ? "var(--warning, #f59e0b)"
                        : this.barColor;

                const rect = this.el("rect", {
                    x: p.left, y, width: barW, height: barH, rx: barH / 2,
                    fill, class: "bnet-bar"
                });

                let label = String(item[lk] ?? '');
                if (label.length > 9) label = label.slice(0, 8) + "…";
                this.text(p.left - 8, y + barH / 2 + 4, label, {
                    "text-anchor": "end", "font-size": "11", "font-weight": "700", fill: "var(--text-light)"
                });

                this.text(this.width - 6, y + barH / 2 + 4, `${val.toFixed(0)}${this.unitLabel}`, {
                    "text-anchor": "end", "font-size": "11", "font-weight": "700"
                });

                const hit = this.el("rect", {
                    x: 0, y: p.top + i * rowH, width: this.width, height: rowH,
                    fill: "transparent", class: "bnet-hit"
                });
                this.bindTooltip(hit, `${item[lk]}: ${val.toFixed(1)}${this.unitLabel}`, {
                    enter: () => rect.classList.add("is-active"),
                    leave: () => rect.classList.remove("is-active")
                });
            });

            this._rendered = true;
        }
    }

    window.BNetHorizontalBarChart = BNetHorizontalBarChart;
    return BNetHorizontalBarChart;
}

// =============================================================================
// Performance Monitor State & Logic
// =============================================================================
const perfClientMap = new Map();
const perfActivityMap = new Map();
const perfCardStateMap = new Map(); // key -> { el, chart }
const perfPendingKeys = new Set();
const perfTextDecoder = new TextDecoder('utf-8');

const perfHistoryBuffer = []; // Rolling 30 snapshots: { time, cpu, gpu, ram }
const MAX_HISTORY_POINTS = 30;
let lastHistoryPushMs = 0;

let perfWs = null;
let perfSortMode = 'name-asc';
let perfHealthFilter = 'all'; // 'all' | 'load' | 'hot'
let perfTrendMetric = 'cpu';  // 'cpu' | 'gpu' | 'ram'
let perfFilterText = '';
let perfRafId = null;
let perfSummaryRafId = null;

let fleetTrendChart = null;
let fleetDiskHBarChart = null;
let fleetHealthChart = null;
let fleetWorkloadChart = null;

const perfCollator = new Intl.Collator(undefined, { numeric: true, sensitivity: 'base' });

const LOAD_WARN_THRESHOLD = 80;
const TEMP_WARN_THRESHOLD = 72;
const TEMP_HOT_THRESHOLD = 82;

function buildPerfWsUrl(path) {
    if (typeof buildWsUrl === 'function') return buildWsUrl(path);
    const { protocol, hostname, host } = window.location;
    const proto = protocol === 'https:' ? 'wss://' : 'ws://';
    const isLocalOrIp = hostname === 'localhost'
        || /^\d{1,3}(\.\d{1,3}){3}$/.test(hostname)
        || hostname.startsWith('[');
    return proto + (isLocalOrIp ? hostname + ':2050' : host) + path;
}

const getPerfEl = (id) => document.getElementById(id);

function setPerfLiveStatus(text, isLive = false) {
    const pill = getPerfEl('perfLiveStatus');
    const label = getPerfEl('perfLiveText');
    if (label) label.textContent = text;
    else if (pill) pill.textContent = text;
    if (pill) pill.classList.toggle('is-live', isLive);
}

function pickField(obj, ...keys) {
    if (!obj) return undefined;
    for (const k of keys) {
        if (obj[k] !== undefined && obj[k] !== null && obj[k] !== '') return obj[k];
    }
    return undefined;
}

function getMergedPerf(key) {
    return Object.assign({}, perfClientMap.get(key) || {}, perfActivityMap.get(key) || {});
}

function toFiniteNumber(val, fallback = 0) {
    const n = Number(val);
    return Number.isFinite(n) ? n : fallback;
}

function clampPct(val) {
    return Math.max(0, Math.min(100, toFiniteNumber(val, 0)));
}

function formatTemp(val) {
    const num = Number(val);
    if (!Number.isFinite(num)) return '—';
    return `${num.toFixed(1)} °C`;
}

function formatMbPair(used, total) {
    const u = Number(used);
    const t = Number(total);
    if (Number.isFinite(u) && Number.isFinite(t) && t > 0) {
        return `${(u / 1024).toFixed(1)} / ${(t / 1024).toFixed(1)} GB`;
    }
    if (Number.isFinite(u)) {
        return `${Math.round(u)} MB`;
    }
    return '—';
}

function getStationSnapshot(key) {
    const d = getMergedPerf(key);
    const cpuPct = clampPct(pickField(d, 'cpuUsagePercent', 'CpuUsagePercent'));
    const ramPct = clampPct(pickField(d, 'ramUsagePercent', 'RamUsagePercent'));
    const gpuPct = clampPct(pickField(d, 'gpuUsagePercent', 'GpuUsagePercent'));
    const diskPct = clampPct(pickField(d, 'diskActivePercent', 'DiskActivePercent'));

    const cpuTemp = Number(pickField(d, 'cpuTempC', 'CpuTempC'));
    const gpuTemp = Number(pickField(d, 'gpuTempC', 'GpuTempC'));
    const diskTemp = Number(pickField(d, 'diskMaxTempC', 'DiskMaxTempC'));

    const validTemps = [cpuTemp, gpuTemp, diskTemp].filter(Number.isFinite);
    const maxTemp = validTemps.length ? Math.max(...validTemps) : NaN;
    const maxLoad = Math.max(cpuPct, gpuPct, ramPct);

    const isHot = Number.isFinite(maxTemp) && maxTemp >= TEMP_HOT_THRESHOLD;
    const isHighLoad = maxLoad >= LOAD_WARN_THRESHOLD || (Number.isFinite(maxTemp) && maxTemp >= TEMP_WARN_THRESHOLD);

    const rawWindows = pickField(
        d,
        'activeWindows',
        'ActiveWindows',
        'topWindows',
        'TopWindows',
        'windows',
        'Windows'
    );
    const singleWindow = pickField(
        d,
        'activeWindow',
        'ActiveWindow',
        'windowTitle',
        'WindowTitle',
        'foregroundWindow',
        'ForegroundWindow',
        'currentWindow',
        'CurrentWindow'
    );

    let windows = [];
    if (Array.isArray(rawWindows)) {
        windows = rawWindows
            .map((w) => {
                if (typeof w === 'string') return w.trim();
                if (w && typeof w === 'object') {
                    return String(w.title || w.Title || w.windowTitle || w.WindowTitle || w.name || w.Name || w.processName || '').trim();
                }
                return '';
            })
            .filter(Boolean);
    } else if (typeof singleWindow === 'string' && singleWindow.trim()) {
        windows = singleWindow
            .split(/\s*\|\s*|\s*;\s*/)
            .map((s) => s.trim())
            .filter(Boolean);
    }

    return {
        key,
        raw: d,
        cpuPct,
        ramPct,
        gpuPct,
        diskPct,
        cpuTemp,
        gpuTemp,
        diskTemp,
        maxTemp,
        maxLoad,
        isHot,
        isHighLoad,
        ramUsedMb: toFiniteNumber(pickField(d, 'ramUsedMb', 'RamUsedMb'), 0),
        ramTotalMb: toFiniteNumber(pickField(d, 'ramTotalMb', 'RamTotalMb'), 0),
        vramUsedMb: toFiniteNumber(pickField(d, 'gpuVramUsedMb', 'GpuVramUsedMb'), 0),
        vramTotalMb: toFiniteNumber(pickField(d, 'gpuVramTotalMb', 'GpuVramTotalMb'), 0),
        ip: pickField(d, 'IPAddress', 'ipAddress', 'IP') || 'Online',
        windows
    };
}

function matchesActiveFilters(snap) {
    const matchesSearch = !perfFilterText || `${snap.key} ${snap.ip}`.toLowerCase().includes(perfFilterText);
    const matchesHealth = perfHealthFilter === 'all'
        || (perfHealthFilter === 'load' && (snap.isHighLoad || snap.isHot))
        || (perfHealthFilter === 'hot' && snap.isHot);
    return matchesSearch && matchesHealth;
}

function buildChartSeries(snap) {
    const peakTemp = Number.isFinite(snap.maxTemp) ? snap.maxTemp : 0;
    return [
        { metric: 'CPU', value: Math.round(snap.cpuPct * 10) / 10 },
        { metric: 'RAM', value: Math.round(snap.ramPct * 10) / 10 },
        { metric: 'GPU', value: Math.round(snap.gpuPct * 10) / 10 },
        { metric: 'Disk', value: Math.round(snap.diskPct * 10) / 10 },
        { metric: 'Temp°C', value: Math.max(0, Math.round(peakTemp * 10) / 10) }
    ];
}

function applyMeterState(el, pct, isTemp = false) {
    if (!el) return;
    const clamped = Math.max(0, Math.min(100, pct));
    el.style.width = `${clamped}%`;
    el.classList.remove('is-ok', 'is-warn', 'is-danger');

    if (isTemp) {
        if (pct >= TEMP_HOT_THRESHOLD) el.classList.add('is-danger');
        else if (pct >= TEMP_WARN_THRESHOLD) el.classList.add('is-warn');
        else el.classList.add('is-ok');
    } else {
        if (pct >= 90) el.classList.add('is-danger');
        else if (pct >= LOAD_WARN_THRESHOLD) el.classList.add('is-warn');
        else el.classList.add('is-ok');
    }
}

function scheduleCardRefresh(key) {
    perfPendingKeys.add(key);
    if (perfRafId !== null) return;

    perfRafId = requestAnimationFrame(() => {
        perfRafId = null;
        const keys = [...perfPendingKeys];
        perfPendingKeys.clear();
        keys.forEach((k) => refreshSingleCard(k));
        scheduleDashboardSummary();
    });
}

function scheduleDashboardSummary() {
    if (perfSummaryRafId !== null) return;
    perfSummaryRafId = requestAnimationFrame(() => {
        perfSummaryRafId = null;
        organizePerfDevices();
        updateDashboardSummaries();
    });
}

function refreshSingleCard(key) {
    const state = perfCardStateMap.get(key);
    if (!state) return;

    const snap = getStationSnapshot(key);
    const { el } = state;

    const setText = (sel, txt) => {
        const node = el.querySelector(sel);
        if (node && node.textContent !== txt) node.textContent = txt;
    };

    setText('.js-cpu-val', `${snap.cpuPct.toFixed(1)}%`);
    setText('.js-cpu-sub', `CPU ${formatTemp(snap.cpuTemp)}`);
    applyMeterState(el.querySelector('.js-cpu-bar'), snap.cpuPct);

    setText('.js-ram-val', `${snap.ramPct.toFixed(1)}%`);
    setText('.js-ram-sub', formatMbPair(snap.ramUsedMb, snap.ramTotalMb));
    applyMeterState(el.querySelector('.js-ram-bar'), snap.ramPct);

    setText('.js-gpu-val', `${snap.gpuPct.toFixed(1)}%`);
    setText('.js-gpu-sub', `GPU ${formatTemp(snap.gpuTemp)}`);
    applyMeterState(el.querySelector('.js-gpu-bar'), snap.gpuPct);

    const vramStr = snap.vramTotalMb > 0 ? formatMbPair(snap.vramUsedMb, snap.vramTotalMb) : '—';
    const thermalText = Number.isFinite(snap.maxTemp) ? formatTemp(snap.maxTemp) : `${snap.diskPct.toFixed(1)}%`;
    setText('.js-temp-val', thermalText);
    setText('.js-temp-sub', vramStr !== '—' ? `VRAM ${vramStr}` : `Disk ${snap.diskPct.toFixed(1)}%`);
    applyMeterState(el.querySelector('.js-temp-bar'), Number.isFinite(snap.maxTemp) ? snap.maxTemp : snap.diskPct, Number.isFinite(snap.maxTemp));

    setText('.js-ip-sub', snap.ip);
    setText('.js-peak-mini', `Disk ${Math.round(snap.diskPct)}% · Peak ${Math.round(snap.maxLoad)}%`);

    el.classList.toggle('is-hot', snap.isHot);
    el.classList.toggle('is-warn', !snap.isHot && snap.isHighLoad);

    const badge = el.querySelector('.js-status-badge');
    const badgeLabel = el.querySelector('.js-status-text');
    if (badge && badgeLabel) {
        badge.classList.remove('is-warn', 'is-hot');
        if (snap.isHot) {
            badge.classList.add('is-hot');
            badgeLabel.textContent = 'Hot';
        } else if (snap.isHighLoad) {
            badge.classList.add('is-warn');
            badgeLabel.textContent = 'High Load';
        } else {
            badgeLabel.textContent = 'Optimal';
        }
    }

    const series = buildChartSeries(snap);
    if (typeof BNetBarChart === 'function') {
        if (!state.chart) {
            const chartHost = el.querySelector('.js-chart-host');
            if (chartHost) {
                state.chart = new BNetBarChart({
                    container: chartHost,
                    data: series,
                    labelKey: 'metric',
                    valueKey: 'value',
                    height: 132,
                    barColor: 'var(--primary, #3b82f6)',
                    unitLabel: 'pts',
                    padding: 22
                });
            }
        } else {
            state.chart.updateData(series);
        }
    }
}

function resetFilteredEmptyState(totalFleetCount) {
    setKpiText('kpiOnlineCount', '0');
    setKpiText('kpiOnlineMeta', totalFleetCount > 0 ? `0 of ${totalFleetCount} stations match filter` : 'Waiting for station telemetry');
    setKpiText('kpiAvgCpu', '0.0%');
    setKpiText('kpiTopCpu', 'Peak: —');
    setKpiBadge('kpiCpuBadge', 'Idle', '');
    setKpiText('kpiAvgRam', '0.0%');
    setKpiText('kpiRamTotal', '0.0 / 0.0 GB allocated');
    setKpiBadge('kpiRamBadge', '0%', '');
    setKpiText('kpiAvgGpu', '0.0%');
    setKpiText('kpiTopGpu', 'Peak: —');
    setKpiBadge('kpiGpuBadge', 'Idle', '');
    setKpiText('kpiVramPct', '0.0%');
    setKpiText('kpiVramTotal', '0.0 / 0.0 GB VRAM');
    setKpiBadge('kpiVramBadge', 'N/A', '');
    setKpiText('kpiAvgDisk', '0.0%');
    setKpiText('kpiTopDisk', 'Busiest I/O: —');
    setKpiBadge('kpiDiskBadge', 'Low', '');
    setKpiText('kpiMaxTemp', '—');
    setKpiText('kpiHotStation', 'Hottest: —');
    setKpiBadge('kpiTempBadge', 'Normal', '');
    setKpiText('kpiHealthScore', totalFleetCount > 0 ? '—' : '100%');
    setKpiText('kpiHealthMeta', totalFleetCount > 0 ? 'No matching stations' : 'Thermal & load headroom');
    setKpiBadge('kpiHealthBadge', totalFleetCount > 0 ? '0/100' : '100/100', totalFleetCount > 0 ? '' : 'is-ok');

    updateFleetCharts([], { optimalCount: 0, highLoadCount: 0, hotCount: 0 }, { gamingCount: 0, activeCount: 0, idleCount: 0 });
    updateActiveWindowsPanel([]);
}

function updateDashboardSummaries() {
    const keys = [...perfClientMap.keys()];
    const allSnapshots = keys.map(getStationSnapshot);
    const totalFleet = allSnapshots.length;

    let fleetLoadCount = 0;
    let fleetHotCount = 0;
    allSnapshots.forEach((s) => {
        if (s.isHot) fleetHotCount++;
        if (s.isHighLoad || s.isHot) fleetLoadCount++;
    });
    updateFilterCounters(totalFleet, fleetLoadCount, fleetHotCount);

    const overviewSection = getPerfEl('perfOverviewSection');
    if (overviewSection) overviewSection.classList.toggle('is-hidden', totalFleet === 0);

    if (!totalFleet) {
        resetFilteredEmptyState(0);
        return;
    }

    const snapshots = allSnapshots.filter(matchesActiveFilters);
    const count = snapshots.length;

    if (!count) {
        resetFilteredEmptyState(totalFleet);
        return;
    }

    let sumCpu = 0, sumRam = 0, sumGpu = 0, sumDisk = 0;
    let totalRamUsedMb = 0, totalRamCapMb = 0;
    let totalVramUsedMb = 0, totalVramCapMb = 0;
    let topCpu = snapshots[0];
    let topGpu = snapshots[0];
    let topDisk = snapshots[0];
    let hottest = null;

    let hotCount = 0, highLoadCount = 0, optimalCount = 0;
    let gamingCount = 0, activeCount = 0, idleCount = 0;

    snapshots.forEach((s) => {
        sumCpu += s.cpuPct;
        sumRam += s.ramPct;
        sumGpu += s.gpuPct;
        sumDisk += s.diskPct;

        totalRamUsedMb += s.ramUsedMb;
        totalRamCapMb += s.ramTotalMb;
        totalVramUsedMb += s.vramUsedMb;
        totalVramCapMb += s.vramTotalMb;

        if (s.cpuPct > topCpu.cpuPct) topCpu = s;
        if (s.gpuPct > topGpu.gpuPct) topGpu = s;
        if (s.diskPct > topDisk.diskPct) topDisk = s;
        if (Number.isFinite(s.maxTemp) && (!hottest || s.maxTemp > hottest.maxTemp)) {
            hottest = s;
        }

        if (s.isHot) hotCount++;
        else if (s.isHighLoad) highLoadCount++;
        else optimalCount++;

        if (s.gpuPct >= 35 || s.cpuPct >= 50) gamingCount++;
        else if (s.cpuPct >= 12 || s.gpuPct >= 10 || s.diskPct >= 15) activeCount++;
        else idleCount++;
    });

    const avgCpu = sumCpu / count;
    const avgRam = sumRam / count;
    const avgGpu = sumGpu / count;
    const avgDisk = sumDisk / count;
    const vramPct = totalVramCapMb > 0 ? (totalVramUsedMb / totalVramCapMb) * 100 : 0;
    const isFiltered = count !== totalFleet;

    setKpiText('kpiOnlineCount', String(count));
    setKpiText(
        'kpiOnlineMeta',
        isFiltered
            ? `${count} of ${totalFleet} PCs · ${gamingCount + activeCount} busy`
            : `${gamingCount + activeCount} busy · ${idleCount} idle`
    );

    setKpiText('kpiAvgCpu', `${avgCpu.toFixed(1)}%`);
    setKpiText('kpiTopCpu', `Peak: ${topCpu.key} (${topCpu.cpuPct.toFixed(0)}%)`);
    setKpiBadge('kpiCpuBadge', avgCpu >= 80 ? 'Heavy' : avgCpu >= 45 ? 'Active' : 'Normal', avgCpu >= 80 ? 'is-danger' : avgCpu >= 45 ? 'is-warn' : 'is-ok');

    setKpiText('kpiAvgRam', `${avgRam.toFixed(1)}%`);
    setKpiText('kpiRamTotal', totalRamCapMb > 0
        ? `${(totalRamUsedMb / 1024).toFixed(1)} / ${(totalRamCapMb / 1024).toFixed(1)} GB`
        : `Across ${count} PCs`);
    setKpiBadge('kpiRamBadge', `${Math.round(avgRam)}%`, avgRam >= 85 ? 'is-danger' : avgRam >= 70 ? 'is-warn' : 'is-ok');

    setKpiText('kpiAvgGpu', `${avgGpu.toFixed(1)}%`);
    setKpiText('kpiTopGpu', `Peak: ${topGpu.key} (${topGpu.gpuPct.toFixed(0)}%)`);
    setKpiBadge('kpiGpuBadge', avgGpu >= 80 ? 'Heavy' : avgGpu >= 35 ? 'Gaming' : 'Light', avgGpu >= 80 ? 'is-warn' : 'is-ok');

    setKpiText('kpiVramPct', totalVramCapMb > 0 ? `${vramPct.toFixed(1)}%` : '—');
    setKpiText('kpiVramTotal', totalVramCapMb > 0
        ? `${(totalVramUsedMb / 1024).toFixed(1)} / ${(totalVramCapMb / 1024).toFixed(1)} GB VRAM`
        : 'VRAM telemetry unavailable');
    setKpiBadge('kpiVramBadge', totalVramCapMb > 0 ? `${Math.round(vramPct)}%` : 'N/A', vramPct >= 85 ? 'is-danger' : vramPct >= 70 ? 'is-warn' : 'is-ok');

    setKpiText('kpiAvgDisk', `${avgDisk.toFixed(1)}%`);
    setKpiText('kpiTopDisk', `Busiest: ${topDisk.key} (${topDisk.diskPct.toFixed(0)}%)`);
    setKpiBadge('kpiDiskBadge', avgDisk >= 70 ? 'Busy' : avgDisk >= 30 ? 'Active' : 'Low', avgDisk >= 70 ? 'is-danger' : avgDisk >= 30 ? 'is-warn' : 'is-ok');

    if (hottest && Number.isFinite(hottest.maxTemp)) {
        setKpiText('kpiMaxTemp', `${hottest.maxTemp.toFixed(1)} °C`);
        setKpiText('kpiHotStation', `Hottest: ${hottest.key}${hotCount ? ` (${hotCount} alert)` : ''}`);
        setKpiBadge(
            'kpiTempBadge',
            hottest.maxTemp >= TEMP_HOT_THRESHOLD ? 'Alert' : hottest.maxTemp >= TEMP_WARN_THRESHOLD ? 'Warm' : 'Cool',
            hottest.maxTemp >= TEMP_HOT_THRESHOLD ? 'is-danger' : hottest.maxTemp >= TEMP_WARN_THRESHOLD ? 'is-warn' : 'is-ok'
        );
    } else {
        setKpiText('kpiMaxTemp', '—');
        setKpiText('kpiHotStation', 'No thermal sensors reported');
        setKpiBadge('kpiTempBadge', 'N/A', '');
    }

    const thermalPenalty = (hotCount / count) * 45;
    const loadPenalty = (highLoadCount / count) * 20;
    const saturationPenalty = Math.max(0, (avgCpu - 70) * 0.4) + Math.max(0, (avgRam - 80) * 0.5);
    const healthScore = Math.max(0, Math.min(100, Math.round(100 - thermalPenalty - loadPenalty - saturationPenalty)));
    setKpiText('kpiHealthScore', `${healthScore}%`);
    setKpiText('kpiHealthMeta', healthScore >= 85 ? 'Optimal headroom' : healthScore >= 65 ? 'Moderate pressure' : 'High load or thermal alert');
    setKpiBadge('kpiHealthBadge', `${healthScore}/100`, healthScore >= 85 ? 'is-ok' : healthScore >= 65 ? 'is-warn' : 'is-danger');

    const now = Date.now();
    if (now - lastHistoryPushMs >= 1500 || perfHistoryBuffer.length === 0) {
        lastHistoryPushMs = now;
        const timeStr = new Date(now).toLocaleTimeString('en-US', { hour12: false, minute: '2-digit', second: '2-digit' });
        perfHistoryBuffer.push({
            time: timeStr,
            cpu: Math.round(avgCpu * 10) / 10,
            gpu: Math.round(avgGpu * 10) / 10,
            ram: Math.round(avgRam * 10) / 10
        });
        if (perfHistoryBuffer.length > MAX_HISTORY_POINTS) perfHistoryBuffer.shift();
    }

    updateFleetCharts(snapshots, { optimalCount, highLoadCount, hotCount }, { gamingCount, activeCount, idleCount });
}

function updateFilterCounters(all, load, hot) {
    setKpiText('perfCountAll', String(all));
    setKpiText('perfCountLoad', String(load));
    setKpiText('perfCountHot', String(hot));
}

function renderTrendLineChart() {
    const lineHost = getPerfEl('perfFleetTrendChart');
    if (!lineHost || typeof BNetLineChart !== 'function') return;

    const colorMap = {
        cpu: 'var(--primary, #3b82f6)',
        gpu: 'var(--accent-pickleball, #10b981)',
        ram: 'var(--accent-billiard, #f59e0b)'
    };

    const points = perfHistoryBuffer.map((pt) => ({
        time: pt.time,
        val: Math.max(0.1, pt[perfTrendMetric] || 0)
    }));

    if (!fleetTrendChart) {
        fleetTrendChart = new BNetLineChart({
            container: lineHost,
            data: points,
            xKey: 'time',
            yKey: 'val',
            height: 165,
            currencySymbol: '',
            strokeColor: colorMap[perfTrendMetric]
        });
    } else {
        fleetTrendChart.strokeColor = colorMap[perfTrendMetric];
        fleetTrendChart.updateData(points);
    }
}

function updateActiveWindowsPanel(snapshots) {
    const listEl = getPerfEl('perfActiveWindowsList');
    const countPill = getPerfEl('perfActiveWinCount');
    if (!listEl) return;

    const rows = [];
    snapshots.forEach((s) => {
        if (s.windows && s.windows.length) {
            s.windows.slice(0, 2).forEach((winTitle) => {
                rows.push({
                    pc: s.key,
                    title: winTitle,
                    isFallback: false
                });
            });
        } else {
            const fallbackLabel = s.gpuPct >= 35 || s.cpuPct >= 50
                ? `Heavy Session (CPU ${Math.round(s.cpuPct)}% · GPU ${Math.round(s.gpuPct)}%)`
                : s.cpuPct >= 12 || s.gpuPct >= 10 || s.diskPct >= 15
                    ? `Active Session (CPU ${Math.round(s.cpuPct)}%)`
                    : 'Desktop / Idle';
            rows.push({
                pc: s.key,
                title: fallbackLabel,
                isFallback: true
            });
        }
    });

    if (countPill) {
        countPill.textContent = String(rows.length);
    }

    if (!rows.length) {
        listEl.innerHTML = `<div class="perf-win-empty">No active window telemetry</div>`;
        return;
    }

    listEl.innerHTML = rows.slice(0, 8).map((r) => `
        <div class="perf-win-row${r.isFallback ? ' is-muted' : ''}" title="${escapePerfHtml(r.pc)}: ${escapePerfHtml(r.title)}">
            <span class="perf-win-pc">${escapePerfHtml(r.pc)}</span>
            <span class="perf-win-title">${escapePerfHtml(r.title)}</span>
        </div>
    `).join('');
}

function updateFleetCharts(snapshots, healthCounts, workloadCounts) {
    renderTrendLineChart();

    const hBarHost = getPerfEl('perfFleetDiskHBar');
    const HBarChartClass = ensureHorizontalBarChartClass();
    if (hBarHost && HBarChartClass) {
        const topDiskStations = [...snapshots]
            .sort((a, b) => b.diskPct - a.diskPct)
            .slice(0, 6)
            .map((s) => ({
                pc: s.key,
                disk: Math.round(s.diskPct * 10) / 10
            }));

        if (!fleetDiskHBarChart) {
            fleetDiskHBarChart = new HBarChartClass({
                container: hBarHost,
                data: topDiskStations,
                labelKey: 'pc',
                valueKey: 'disk',
                height: 165,
                barColor: 'var(--primary, #3b82f6)',
                unitLabel: '%'
            });
        } else {
            fleetDiskHBarChart.updateData(topDiskStations);
        }
    }

    const healthHost = getPerfEl('perfFleetHealthChart');
    const healthLegend = getPerfEl('perfFleetHealthLegend');
    if (healthHost && typeof BNetDonutChart === 'function') {
        const healthData = [
            { label: 'Optimal', value: healthCounts.optimalCount, color: 'var(--accent-pickleball, #10b981)' },
            { label: 'High Load', value: healthCounts.highLoadCount, color: 'var(--accent-billiard, #f59e0b)' },
            { label: 'Thermal', value: healthCounts.hotCount, color: 'var(--accent-pingpong, #ef4444)' }
        ];

        const renderLegend = (items) => {
            if (!healthLegend) return;
            healthLegend.innerHTML = items.map((item) => `
                <div class="legend-item">
                    <span class="legend-color" style="background:${item.color};"></span>
                    <span>${item.label}</span>
                    <strong style="margin-left:auto;color:var(--text-light);">${item.value}</strong>
                </div>
            `).join('');
        };

        if (!fleetHealthChart) {
            fleetHealthChart = new BNetDonutChart({
                container: healthHost,
                data: healthData,
                radius: 48,
                onLegendUpdate: renderLegend
            });
        } else {
            fleetHealthChart.updateData(healthData);
        }
    }

    const workHost = getPerfEl('perfWorkloadPieChart');
    const workLegend = getPerfEl('perfWorkloadPieLegend');
    if (workHost && typeof BNetDonutChart === 'function') {
        const workData = [
            { label: 'Gaming', value: workloadCounts.gamingCount, color: 'var(--primary, #3b82f6)' },
            { label: 'Active', value: workloadCounts.activeCount, color: 'var(--accent-pickleball, #10b981)' },
            { label: 'Idle', value: workloadCounts.idleCount, color: 'var(--text-light-secondary, #94a3b8)' }
        ];

        const renderWorkLegend = (items) => {
            if (!workLegend) return;
            workLegend.innerHTML = items.map((item) => `
                <div class="legend-item">
                    <span class="legend-color" style="background:${item.color};"></span>
                    <span>${item.label}</span>
                    <strong style="margin-left:auto;color:var(--text-light);">${item.value}</strong>
                </div>
            `).join('');
        };

        if (!fleetWorkloadChart) {
            fleetWorkloadChart = new BNetDonutChart({
                container: workHost,
                data: workData,
                radius: 48,
                onLegendUpdate: renderWorkLegend
            });
        } else {
            fleetWorkloadChart.updateData(workData);
        }
    }

    updateActiveWindowsPanel(snapshots);
}

function setKpiText(id, value) {
    const el = getPerfEl(id);
    if (el && el.textContent !== value) el.textContent = value;
}

function setKpiBadge(id, text, stateClass) {
    const el = getPerfEl(id);
    if (!el) return;
    if (el.textContent !== text) el.textContent = text;
    el.classList.remove('is-ok', 'is-warn', 'is-danger', 'is-live');
    if (stateClass) el.classList.add(stateClass);
}

function connectPerfWebSocket() {
    if (perfWs && (perfWs.readyState === WebSocket.OPEN || perfWs.readyState === WebSocket.CONNECTING)) {
        return;
    }

    setPerfLiveStatus('Connecting…', false);
    perfWs = new WebSocket(buildPerfWsUrl('/ws/browser'));
    perfWs.binaryType = 'arraybuffer';

    perfWs.onopen = () => {
        setPerfLiveStatus('Live', true);
    };

    perfWs.onmessage = (e) => {
        if (!(e.data instanceof ArrayBuffer) || !e.data.byteLength) return;
        const bytes = new Uint8Array(e.data);
        const type = bytes[0];
        if (type !== 0x11 && type !== 0x12) return;

        try {
            const data = JSON.parse(perfTextDecoder.decode(bytes.subarray(1)));
            setPerfLiveStatus(`Live • ${new Date().toLocaleTimeString('en-US', { hour12: false })}`, true);
            if (type === 0x11) handlePerfClientList(data);
            if (type === 0x12) handlePerfActivity(data);
        } catch (err) {
            console.error('Performance WS Parse Error:', err);
        }
    };

    perfWs.onerror = () => {
        try { perfWs.close(); } catch { }
    };

    perfWs.onclose = () => {
        setPerfLiveStatus('Reconnecting…', false);
        clearTimeout(perfWs._retry);
        perfWs._retry = setTimeout(connectPerfWebSocket, 1500);
    };
}

function handlePerfClientList(clients) {
    const nextMap = new Map();
    if (Array.isArray(clients)) {
        clients.forEach((c) => {
            const name = c?.ClientName || c?.clientName;
            if (name) nextMap.set(name.toUpperCase(), c);
        });
    }

    const keysChanged =
        nextMap.size !== perfClientMap.size ||
        [...nextMap.keys()].some((k) => !perfClientMap.has(k));

    perfClientMap.clear();
    nextMap.forEach((v, k) => perfClientMap.set(k, v));

    if (keysChanged) {
        renderPerfDevices([...perfClientMap.keys()]);
    } else {
        perfClientMap.forEach((_, k) => scheduleCardRefresh(k));
    }
}

function handlePerfActivity(activity) {
    const name = activity?.clientName || activity?.ClientName;
    if (!name) return;
    const key = name.toUpperCase();

    perfActivityMap.set(key, activity);

    if (!perfClientMap.has(key)) {
        perfClientMap.set(key, { ClientName: key });
        renderPerfDevices([...perfClientMap.keys()]);
        return;
    }

    scheduleCardRefresh(key);
}

function renderPerfDevices(keys) {
    const list = getPerfEl('perfDeviceList');
    if (!list) return;

    if (!keys.length) {
        perfCardStateMap.forEach((s) => s.chart?.destroy?.());
        perfCardStateMap.clear();
        list.innerHTML = `
            <div class="perf-no-devices" id="perfNoDevices">
                <svg viewBox="0 0 24 24">
                    <path d="M21 2H3c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h7v2H8v2h8v-2h-2v-2h7c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm0 14H3V4h18v12z"/>
                </svg>
                <div class="perf-empty-title">Waiting for connected PCs…</div>
                <div class="perf-empty-sub">Client performance metrics will appear here once stations connect.</div>
            </div>
        `;
        organizePerfDevices();
        updateDashboardSummaries();
        return;
    }

    getPerfEl('perfNoDevices')?.remove();

    const seen = new Set();

    keys.forEach((key) => {
        seen.add(key);
        let state = perfCardStateMap.get(key);

        if (!state) {
            const el = document.createElement('div');
            el.className = 'perf-card';
            el.dataset.name = key;
            el.innerHTML = `
                <div class="perf-card-top">
                    <div class="perf-avatar-wrap">
                        <div class="perf-avatar">${escapePerfHtml(key)}</div>
                        <div class="perf-station-meta">
                            <span class="perf-ip-label js-ip-sub">Online</span>
                            <span class="perf-peak-mini js-peak-mini">Disk 0% · Peak 0%</span>
                        </div>
                    </div>
                    <div class="perf-status-badge js-status-badge">
                        <span class="perf-dot"></span>
                        <span class="js-status-text">Optimal</span>
                    </div>
                </div>
                <div class="perf-chart-wrap">
                    <div class="chart-container js-chart-host"></div>
                </div>
                <div class="perf-summary-strip">
                    <div class="perf-stat-chip">
                        <div class="perf-stat-head">
                            <span class="perf-stat-k">CPU</span>
                            <span class="perf-stat-v js-cpu-val">—</span>
                        </div>
                        <div class="perf-meter"><div class="perf-meter-fill js-cpu-bar"></div></div>
                        <span class="perf-stat-s js-cpu-sub">CPU —</span>
                    </div>
                    <div class="perf-stat-chip">
                        <div class="perf-stat-head">
                            <span class="perf-stat-k">RAM</span>
                            <span class="perf-stat-v js-ram-val">—</span>
                        </div>
                        <div class="perf-meter"><div class="perf-meter-fill js-ram-bar"></div></div>
                        <span class="perf-stat-s js-ram-sub">—</span>
                    </div>
                    <div class="perf-stat-chip">
                        <div class="perf-stat-head">
                            <span class="perf-stat-k">GPU</span>
                            <span class="perf-stat-v js-gpu-val">—</span>
                        </div>
                        <div class="perf-meter"><div class="perf-meter-fill js-gpu-bar"></div></div>
                        <span class="perf-stat-s js-gpu-sub">GPU —</span>
                    </div>
                    <div class="perf-stat-chip">
                        <div class="perf-stat-head">
                            <span class="perf-stat-k">THERMAL</span>
                            <span class="perf-stat-v js-temp-val">—</span>
                        </div>
                        <div class="perf-meter"><div class="perf-meter-fill js-temp-bar"></div></div>
                        <span class="perf-stat-s js-temp-sub">—</span>
                    </div>
                </div>`;

            list.appendChild(el);
            state = { el, chart: null };
            perfCardStateMap.set(key, state);
        }

        refreshSingleCard(key);
    });

    [...perfCardStateMap.keys()].forEach((key) => {
        if (seen.has(key)) return;
        const state = perfCardStateMap.get(key);
        state?.chart?.destroy?.();
        state?.el?.remove();
        perfCardStateMap.delete(key);
    });

    organizePerfDevices();
    updateDashboardSummaries();
}

function organizePerfDevices() {
    const list = getPerfEl('perfDeviceList');
    if (!list) return;

    const entries = [...perfCardStateMap.entries()].map(([key, state]) => ({
        key,
        state,
        snap: getStationSnapshot(key)
    }));

    entries.sort((a, b) => {
        if (perfSortMode === 'name-desc') return -perfCollator.compare(a.key, b.key);
        if (perfSortMode === 'load-desc') return (b.snap.maxLoad - a.snap.maxLoad) || perfCollator.compare(a.key, b.key);
        if (perfSortMode === 'disk-desc') return (b.snap.diskPct - a.snap.diskPct) || perfCollator.compare(a.key, b.key);
        if (perfSortMode === 'temp-desc') {
            const ta = Number.isFinite(a.snap.maxTemp) ? a.snap.maxTemp : -1;
            const tb = Number.isFinite(b.snap.maxTemp) ? b.snap.maxTemp : -1;
            return (tb - ta) || perfCollator.compare(a.key, b.key);
        }
        return perfCollator.compare(a.key, b.key);
    });

    const orderedEls = entries.map((e) => e.state.el);
    const current = [...list.querySelectorAll(':scope > .perf-card')];
    if (orderedEls.length !== current.length || orderedEls.some((c, i) => c !== current[i])) {
        orderedEls.forEach((c) => list.appendChild(c));
    }

    let visible = 0;
    entries.forEach(({ state, snap }) => {
        const show = matchesActiveFilters(snap);
        state.el.classList.toggle('is-hidden', !show);
        if (show) visible++;
    });

    const total = entries.length;
    let nm = getPerfEl('perfNoMatch');
    if (total && !visible) {
        if (!nm) {
            nm = document.createElement('div');
            nm.id = 'perfNoMatch';
            nm.className = 'perf-no-devices';
            nm.innerHTML = `
                <div class="perf-empty-title">No matching stations</div>
                <div class="perf-empty-sub">Try clearing your search term or switching the health filter above.</div>
            `;
            list.appendChild(nm);
        }
    } else {
        nm?.remove();
    }
}

function escapePerfHtml(str) {
    return str ? String(str).replace(/[&<>]/g, (s) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[s])) : '';
}

function applyFilterOrSortChange() {
    organizePerfDevices();
    updateDashboardSummaries();
}

document.addEventListener('DOMContentLoaded', () => {
    getPerfEl('perfSortSelect')?.addEventListener('change', (e) => {
        perfSortMode = e.target.value;
        applyFilterOrSortChange();
    });

    getPerfEl('perfSearch')?.addEventListener('input', (e) => {
        perfFilterText = e.target.value.trim().toLowerCase();
        applyFilterOrSortChange();
    });

    document.querySelectorAll('.perf-filter-pill').forEach((btn) => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('.perf-filter-pill').forEach((b) => b.classList.remove('is-active'));
            btn.classList.add('is-active');
            perfHealthFilter = btn.dataset.filter || 'all';
            applyFilterOrSortChange();
        });
    });

    document.querySelectorAll('#perfTrendTabs .perf-tab-btn').forEach((btn) => {
        btn.addEventListener('click', () => {
            document.querySelectorAll('#perfTrendTabs .perf-tab-btn').forEach((b) => b.classList.remove('is-active'));
            btn.classList.add('is-active');
            perfTrendMetric = btn.dataset.metric || 'cpu';
            renderTrendLineChart();
        });
    });

    connectPerfWebSocket();
});