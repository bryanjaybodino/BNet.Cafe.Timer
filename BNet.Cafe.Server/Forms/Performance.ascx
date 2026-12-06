<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Performance.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Performance" %>

<div class="perf-app perf-page" id="perfApp">
    <main class="perf-main">
        <!-- Compact Header & Controls Toolbar -->
        <header class="perf-toolbar">
            <div class="perf-toolbar-title">
                <h2 class="perf-heading">Performance Monitor</h2>
                <span class="perf-live-pill" id="perfLiveStatus">
                    <span class="perf-live-dot"></span>
                    <span id="perfLiveText">Connecting…</span>
                </span>
            </div>

            <div class="perf-toolbar-tools">
                <div class="perf-filter-group" role="group" aria-label="Health filter">
                    <button type="button" class="perf-filter-pill is-active" data-filter="all">All <span id="perfCountAll">0</span></button>
                    <button type="button" class="perf-filter-pill" data-filter="load">High Load <span id="perfCountLoad">0</span></button>
                    <button type="button" class="perf-filter-pill" data-filter="hot">Thermal <span id="perfCountHot">0</span></button>
                </div>

                <label class="perf-search-box">
                    <svg viewBox="0 0 24 24">
                        <path d="M15.5 14h-.79l-.28-.27A6.47 6.47 0 0 0 16 9.5 6.5 6.5 0 1 0 9.5 16c1.61 0 3.09-.59 4.23-1.57l.27.28v.79l5 4.99L20.49 19l-4.99-5zm-6 0C7.01 14 5 11.99 5 9.5S7.01 5 9.5 5 14 7.01 14 9.5 11.99 14 9.5 14z" />
                    </svg>
                    <input type="search" class="perf-search-input" id="perfSearch" placeholder="Search PC or IP…" autocomplete="off" />
                </label>

                <select class="perf-sort-select" id="perfSortSelect" aria-label="Sort stations">
                    <option value="name-asc">Name: A → Z</option>
                    <option value="name-desc">Name: Z → A</option>
                    <option value="load-desc">Load: High → Low</option>
                    <option value="temp-desc">Temp: Hot → Cool</option>
                    <option value="disk-desc">Disk I/O: High → Low</option>
                </select>
            </div>
        </header>

        <!-- Scrollable Telemetry Body -->
        <div class="perf-scroll-body">
            <!-- Compact 8-Card Fleet KPI Summary Strip -->
            <section class="perf-kpi-strip" aria-label="Fleet telemetry summary">
                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon blue"><i class="fa-solid fa-desktop"></i></span>
                            <div>
                                <span class="perf-kpi-label">Stations</span>
                                <div class="perf-kpi-value" id="kpiOnlineCount">0</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge is-live" id="kpiOnlineBadge">Live</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiOnlineMeta">Waiting for station telemetry</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon blue"><i class="fa-solid fa-microchip"></i></span>
                            <div>
                                <span class="perf-kpi-label">Avg CPU</span>
                                <div class="perf-kpi-value" id="kpiAvgCpu">0.0%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiCpuBadge">Idle</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiTopCpu">Peak: —</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon yellow"><i class="fa-solid fa-memory"></i></span>
                            <div>
                                <span class="perf-kpi-label">RAM Pool</span>
                                <div class="perf-kpi-value" id="kpiAvgRam">0.0%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiRamBadge">0%</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiRamTotal">0.0 / 0.0 GB allocated</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon green"><i class="fa-solid fa-tv"></i></span>
                            <div>
                                <span class="perf-kpi-label">Avg GPU</span>
                                <div class="perf-kpi-value" id="kpiAvgGpu">0.0%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiGpuBadge">Idle</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiTopGpu">Peak: —</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon blue"><i class="fa-solid fa-layer-group"></i></span>
                            <div>
                                <span class="perf-kpi-label">VRAM Pool</span>
                                <div class="perf-kpi-value" id="kpiVramPct">0.0%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiVramBadge">0%</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiVramTotal">0.0 / 0.0 GB VRAM</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon yellow"><i class="fa-solid fa-hard-drive"></i></span>
                            <div>
                                <span class="perf-kpi-label">Disk I/O</span>
                                <div class="perf-kpi-value" id="kpiAvgDisk">0.0%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiDiskBadge">Low</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiTopDisk">Busiest I/O: —</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon red"><i class="fa-solid fa-temperature-high"></i></span>
                            <div>
                                <span class="perf-kpi-label">Peak Temp</span>
                                <div class="perf-kpi-value" id="kpiMaxTemp">—</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge" id="kpiTempBadge">Normal</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiHotStation">Hottest: —</div>
                </article>

                <article class="perf-kpi-card">
                    <div class="perf-kpi-top">
                        <div class="perf-kpi-left">
                            <span class="perf-kpi-icon green"><i class="fa-solid fa-heart-pulse"></i></span>
                            <div>
                                <span class="perf-kpi-label">Health Index</span>
                                <div class="perf-kpi-value" id="kpiHealthScore">100%</div>
                            </div>
                        </div>
                        <span class="perf-kpi-badge is-ok" id="kpiHealthBadge">100/100</span>
                    </div>
                    <div class="perf-kpi-meta" id="kpiHealthMeta">Thermal &amp; load headroom</div>
                </article>
            </section>

            <!-- Fleet Analytics Charts Section -->
            <section class="perf-analytics-grid" id="perfOverviewSection" aria-label="Fleet analytics charts">
                <!-- 1. Line Graph: Live Fleet Trend -->
                <div class="perf-panel perf-span-2">
                    <div class="perf-panel-head">
                        <span class="perf-panel-title">Live Utilization Trend</span>
                        <div class="perf-chart-tabs" id="perfTrendTabs">
                            <button type="button" class="perf-tab-btn is-active" data-metric="cpu">CPU %</button>
                            <button type="button" class="perf-tab-btn" data-metric="gpu">GPU %</button>
                            <button type="button" class="perf-tab-btn" data-metric="ram">RAM %</button>
                        </div>
                    </div>
                    <div class="chart-container" id="perfFleetTrendChart"></div>
                </div>

                <!-- 2. Horizontal Bar Graph: Storage & Bottleneck Ranking -->
                <div class="perf-panel">
                    <div class="perf-panel-head">
                        <span class="perf-panel-title">Disk I/O Ranking</span>
                        <span class="perf-mini-pill">Top 6</span>
                    </div>
                    <div class="chart-container" id="perfFleetDiskHBar"></div>
                </div>

                <!-- 3. Donut Graph: Fleet Health Status -->
                <div class="perf-panel">
                    <div class="perf-panel-head">
                        <span class="perf-panel-title">Thermal &amp; Load Health</span>
                    </div>
                    <div class="perf-donut-wrap">
                        <div class="chart-container" id="perfFleetHealthChart"></div>
                        <div class="legend-container" id="perfFleetHealthLegend"></div>
                    </div>
                </div>

                <!-- 4. Donut Graph: Workload Profile -->
                <div class="perf-panel">
                    <div class="perf-panel-head">
                        <span class="perf-panel-title">Workload Profile</span>
                    </div>
                    <div class="perf-donut-wrap">
                        <div class="chart-container" id="perfWorkloadPieChart"></div>
                        <div class="legend-container" id="perfWorkloadPieLegend"></div>
                    </div>
                </div>

                <!-- 5. Active Windows Feed -->
                <div class="perf-panel">
                    <div class="perf-panel-head">
                        <span class="perf-panel-title">Active Windows</span>
                        <span class="perf-mini-pill" id="perfActiveWinCount">0</span>
                    </div>
                    <div class="perf-win-list" id="perfActiveWindowsList">
                        <div class="perf-win-empty">No active window telemetry</div>
                    </div>
                </div>
            </section>

            <!-- Station Cards Grid -->
            <section class="perf-grid" id="perfDeviceList" aria-label="Connected stations">
                <div class="perf-no-devices" id="perfNoDevices">
                    <svg viewBox="0 0 24 24">
                        <path d="M21 2H3c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h7v2H8v2h8v-2h-2v-2h7c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2zm0 14H3V4h18v12z" />
                    </svg>
                    <div class="perf-empty-title">Waiting for connected PCs…</div>
                    <div class="perf-empty-sub">Client performance metrics will appear here once stations connect.</div>
                </div>
            </section>
        </div>
    </main>
</div>
