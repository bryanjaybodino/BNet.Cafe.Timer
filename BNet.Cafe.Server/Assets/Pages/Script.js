// =============================================================================
// DOM Elements & Theme Settings
// =============================================================================
const sidebar = document.getElementById('sidebar');
const mainWrapper = document.getElementById('mainWrapper');
const toggleBtn = document.getElementById('toggleBtn');
const themeToggle = document.getElementById('themeToggle');
const container = document.querySelector('.container');
const html = document.documentElement;

// Mobile Viewport Check
const isMobile = () => window.innerWidth <= 768;

// Sidebar Toggle Handler
if (toggleBtn) {
    toggleBtn.addEventListener('click', () => {
        if (isMobile()) {
            if (sidebar) sidebar.classList.toggle('mobile-visible');
            if (container) container.classList.toggle('sidebar-open');
        } else {
            if (sidebar) sidebar.classList.toggle('collapsed');
            if (mainWrapper) mainWrapper.classList.toggle('expanded');
        }
    });
}

// Mobile Overlay and Link Handlers
document.querySelectorAll('.sidebar-menu a').forEach(link => {
    link.addEventListener('click', () => {
        if (isMobile() && sidebar && container) {
            sidebar.classList.remove('mobile-visible');
            container.classList.remove('sidebar-open');
        }
    });
});

if (container) {
    container.addEventListener('click', (e) => {
        if (isMobile() && e.target === container && sidebar && sidebar.classList.contains('mobile-visible')) {
            sidebar.classList.remove('mobile-visible');
            container.classList.remove('sidebar-open');
        }
    });
}

window.addEventListener('resize', () => {
    if (!isMobile() && sidebar && container) {
        sidebar.classList.remove('mobile-visible');
        container.classList.remove('sidebar-open');
    }
});
function truncateUserMenuText(maxChars = 16) {
    document.querySelectorAll(
        '.user-menu .user-name, .user-menu .user-info > :first-child, .user-menu [id$="label_FullName"]'
    ).forEach(el => {
        if (el.closest('.dropdown-menu, .user-dropdown, .bnet-dropdown-menu, [class*="logout"]')) return;

        const full = (el.getAttribute('data-full-text') || el.textContent || '').trim();
        if (!full) return;

        el.setAttribute('data-full-text', full);
        el.setAttribute('title', full);

        el.textContent = full.length > maxChars
            ? full.slice(0, maxChars).trimEnd() + '...'
            : full;
    });
}
// Trim .user-avatar text to 2 characters max (handles server-rendered initials like "MWM")
function normalizeUserAvatars() {
    document.querySelectorAll('.user-avatar').forEach(avatar => {
        const text = (avatar.textContent || '').trim().toUpperCase();
        if (text.length > 2) {
            avatar.textContent = text.slice(0, 2);
        }
    });
}

// Auto-expand parent <details> menu-group if an active sub-item is present
document.addEventListener('DOMContentLoaded', () => {
    normalizeUserAvatars();
    truncateUserMenuText(10);

    const activeLink = document.querySelector('.sidebar-menu a.active');
    if (activeLink) {
        const parentDetails = activeLink.closest('details.menu-group');
        if (parentDetails) {
            parentDetails.setAttribute('open', '');
        }
    }

    // Populate data-tooltip for all menu links and headers
    document.querySelectorAll('.sidebar-menu a, .menu-header').forEach(item => {
        const span = item.querySelector('span');
        const tooltipText = item.getAttribute('title') || (span ? span.textContent.trim() : '');
        if (tooltipText) {
            item.setAttribute('data-tooltip', tooltipText);
            // Remove the native browser tooltip so only the custom one is shown
            item.removeAttribute('title');
        }
    });
});
// Initialize theme icon on DOM load
const currentTheme = html.getAttribute('data-theme') || 'light';
updateThemeIcon(currentTheme);

if (themeToggle) {
    themeToggle.addEventListener('click', () => {
        const theme = html.getAttribute('data-theme') === 'light' ? 'dark' : 'light';
        html.setAttribute('data-theme', theme);
        localStorage.setItem('theme', theme);
        updateThemeIcon(theme);
    });
}

function updateThemeIcon(theme) {
    if (themeToggle) {
        themeToggle.innerHTML = theme === 'light' ? '<i class="fas fa-moon"></i>' : '<i class="fas fa-sun"></i>';
    }
}



// =============================================================================
// Custom Sidebar Tooltip (shown only while the sidebar is collapsed)
// =============================================================================
(function () {
    const SELECTOR = '.sidebar-menu a[data-tooltip], .sidebar-menu .menu-header[data-tooltip]';
    let tip = null;
    let activeEl = null;

    function ensureTip() {
        if (!tip) {
            tip = document.createElement('div');
            tip.className = 'sb-tooltip';
            tip.setAttribute('role', 'tooltip');
            document.body.appendChild(tip);
        }
        return tip;
    }

    function showTip(el) {
        if (!sidebar || !sidebar.classList.contains('collapsed') || isMobile()) return;
        const text = el.getAttribute('data-tooltip');
        if (!text) return;

        const t = ensureTip();
        const itemRect = el.getBoundingClientRect();
        const sidebarRect = sidebar.getBoundingClientRect();

        t.textContent = text;
        t.style.left = (sidebarRect.right + 12) + 'px';
        t.style.top = (itemRect.top + itemRect.height / 2) + 'px';
        t.classList.add('show');
        activeEl = el;
    }

    function hideTip() {
        if (tip) tip.classList.remove('show');
        activeEl = null;
    }

    document.addEventListener('mouseover', (e) => {
        const el = e.target.closest ? e.target.closest(SELECTOR) : null;
        if (el) {
            if (el !== activeEl) showTip(el);
        } else if (activeEl) {
            hideTip();
        }
    });

    document.addEventListener('focusin', (e) => {
        const el = e.target.closest ? e.target.closest(SELECTOR) : null;
        if (el) showTip(el);
    });
    document.addEventListener('focusout', hideTip);
    document.addEventListener('click', hideTip);

    if (sidebar) {
        sidebar.addEventListener('mouseleave', hideTip);
        sidebar.addEventListener('scroll', hideTip);
    }
    window.addEventListener('resize', hideTip);
})();


// =============================================================================
// XSS Helper & Input Sanitization
// =============================================================================
function sanitizeInput(value) {
    if (value === null || value === undefined) return '';
    const str = String(value).trim();

    const xssPattern = /<script[\s\S]*?>[\s\S]*?<\/script>/gi;
    const tagPattern = /<[^>]+>/g;
    const eventPattern = /on\w+\s*=/gi;
    const jsProtocol = /javascript\s*:/gi;
    const dataProtocol = /data\s*:/gi;

    if (
        xssPattern.test(str) ||
        tagPattern.test(str) ||
        eventPattern.test(str) ||
        jsProtocol.test(str) ||
        dataProtocol.test(str)
    ) {
        return null; // Signal: Input contains illegal script pattern
    }

    return str;
}

// =============================================================================
// Validation Functions (Pure Vanilla JavaScript)
// =============================================================================
function requiredValidation(id) {
    var element = document.getElementById(id);
    if (!element) return false;

    var value = sanitizeInput(element.value);

    element.classList.remove('is-valid', 'is-invalid');

    // Look for Select2 or VirtualSelect container
    var nextContainer = element.nextElementSibling;
    var hasCustomSelect = nextContainer && (
        nextContainer.classList.contains('select2-container') ||
        nextContainer.classList.contains('v-select-container')
    );

    if (hasCustomSelect) {
        nextContainer.classList.remove('is-valid', 'is-invalid');
    }

    if (value === null) {
        element.classList.add('is-invalid');
        if (hasCustomSelect) nextContainer.classList.add('is-invalid');
        ShowAlert('Invalid input detected. HTML/script tags are not allowed.');
        return false;
    }

    if (value !== '' && value !== '0') {
        element.classList.add('is-valid');
        if (hasCustomSelect) nextContainer.classList.add('is-valid');
        return true;
    } else {
        element.classList.add('is-invalid');
        if (hasCustomSelect) nextContainer.classList.add('is-invalid');
        return false;
    }
}
function emailValidation(id) {
    var text = document.getElementById(id);
    if (!text) return false;

    text.classList.remove('is-valid', 'is-invalid');

    var value = sanitizeInput(text.value);

    if (value === null) {
        text.classList.add('is-invalid');
        ShowAlert('Invalid input detected. HTML/script tags are not allowed.');
        return false;
    }

    let res = /^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/;
    if (res.test(value)) {
        text.classList.add('is-valid');
        return true;
    } else {
        text.classList.add('is-invalid');
        ShowAlert('Please enter a valid email address.');
        return false;
    }
}

function compareValidation(text1, text2) {
    var validationTextarea = document.getElementById(text1);
    var text = document.getElementById(text2);
    if (!validationTextarea || !text) return false;

    text.classList.remove('is-valid', 'is-invalid');

    var v1 = sanitizeInput(validationTextarea.value);
    var v2 = sanitizeInput(text.value);

    if (v1 === null || v2 === null) {
        text.classList.add('is-invalid');
        ShowAlert('Invalid input detected. HTML/script tags are not allowed.');
        return false;
    }

    if (v1 === v2) {
        text.classList.add('is-valid');
        return true;
    } else {
        text.classList.add('is-invalid');
        ShowAlert('Fields do not match. Please try again.');
        return false;
    }
}

function RangeValidation(text1, text2) {
    var validationTextarea = document.getElementById(text1);
    var text = document.getElementById(text2);
    if (!validationTextarea || !text) return false;

    validationTextarea.classList.remove('is-valid', 'is-invalid');
    text.classList.remove('is-valid', 'is-invalid');

    var value1 = sanitizeInput(validationTextarea.value);
    var value2 = sanitizeInput(text.value);

    if (value1 === null || value2 === null) {
        validationTextarea.classList.add('is-invalid');
        text.classList.add('is-invalid');
        ShowAlert('Invalid input detected. HTML/script tags are not allowed.');
        return false;
    }

    var num1 = parseFloat(value1);
    var num2 = parseFloat(value2);
    var date1 = new Date(value1);
    var date2 = new Date(value2);

    if (!isNaN(num1) && !isNaN(num2) && value1 !== '' && value2 !== '') {
        if (num1 <= num2) {
            validationTextarea.classList.add('is-valid');
            text.classList.add('is-valid');
            return true;
        }
    } else if (!isNaN(date1) && !isNaN(date2)) {
        if (date1 <= date2) {
            validationTextarea.classList.add('is-valid');
            text.classList.add('is-valid');
            return true;
        }
    }

    validationTextarea.classList.add('is-invalid');
    text.classList.add('is-invalid');
    return false;
}

function RangeMinTodayValidation(text1) {
    var validationTextarea = document.getElementById(text1);
    if (!validationTextarea) return false;

    if (validationTextarea.getAttribute('type') !== 'date') return true;

    validationTextarea.classList.remove('is-valid', 'is-invalid');

    var value1 = sanitizeInput(validationTextarea.value);

    if (value1 === null) {
        validationTextarea.classList.add('is-invalid');
        ShowAlert('Invalid input detected. HTML/script tags are not allowed.');
        return false;
    }

    var date1 = new Date(value1);
    var today = new Date();
    today.setHours(0, 0, 0, 0);

    if (!isNaN(date1) && date1 >= today) {
        validationTextarea.classList.add('is-valid');
        return true;
    }

    validationTextarea.classList.add('is-invalid');
    return false;
}

// =============================================================================
// Input Filters & Formatters
// =============================================================================
//oninput="return NumberOnly(this);"
function NumberOnly(e) {
    if (!e || e.type === "number") return;

    e.value = String(e.value || "")
        .replace(/\D/g, "")
        .replace(/^0+/, "");
}
//oninput="return DecimalOnly(this);"
function DecimalOnly(e) {
    // Determine whether 'e' is the HTML element or an Event object
    var input = e.target || e.srcElement || e;
    if (!input || typeof input.value === "undefined") return;

    // Strip non-numeric and non-decimal characters
    input.value = input.value.replace(/[^0-9.]/g, '');

    // Allow only a single decimal point
    if ((input.value.match(/\./g) || []).length > 1) {
        input.value = input.value.replace(/\.+$/, '');
    }
}
//oninput="formatNumberWithComma(this)" 
function formatNumberWithComma(e) {
    let value = e.value.replace(/,/g, '');
    if (value === '' || value === '.') return;
    const parts = value.split('.');
    let integerPart = parts[0];
    const decimalPart = parts[1];
    integerPart = integerPart.replace(/\B(?=(\d{3})+(?!\d))/g, ',');
    e.value = decimalPart !== undefined ? `${integerPart}.${decimalPart}` : integerPart;
}
//oninput="limitTo24(this)"
function limitTo24(el) {
    if (el.value === "") return;
    let value = Number(el.value);
    if (value < 0) el.value = 0;
    if (value > 24) el.value = 24;
}

window.addEventListener('pageshow', (event) => {
    // event.persisted is true if the page was restored from the bfcache (e.g., Alt + Left Arrow)
    if (event.persisted) {
        const loadingOverlay = document.getElementById('bnet-page-loading-overlay');
        if (loadingOverlay) {
            loadingOverlay.classList.remove('active');
        }
    }
});

// =============================================================================
// Server Version Status Check (version.txt vs GitHub main)
// =============================================================================
(function () {
    function applyVersionBadge(res) {
        const badge = document.getElementById('serverVersionBadge');
        const textEl = document.getElementById('serverVersionText');
        if (!badge || !textEl) return;

        badge.classList.remove('status-checking', 'status-uptodate', 'status-outdated', 'status-offline', 'status-error');

        if (!res) {
            badge.classList.add('status-offline');
            textEl.textContent = 'Version unavailable';
            badge.setAttribute('title', 'Could not check server version.');
            return;
        }

        const statusClass = 'status-' + (res.status || 'offline');
        badge.classList.add(statusClass);
        textEl.textContent = res.message || 'Version unknown';

        const tooltipLines = [];
        if (res.installedSha) tooltipLines.push('Installed: ' + res.installedSha);
        if (res.latestSha) tooltipLines.push('Latest main: ' + res.latestSha);
        if (res.commitMessage) tooltipLines.push('Commit: ' + res.commitMessage);
        if (res.sourceFile) tooltipLines.push('File: ' + res.sourceFile);
        badge.setAttribute('title', tooltipLines.join('\n') || res.message || '');
    }

    function checkServerVersion() {
        if (typeof PageMethods !== 'undefined' && PageMethods && typeof PageMethods.GetServerVersionStatus === 'function') {
            PageMethods.GetServerVersionStatus(
                function (res) { applyVersionBadge(res); },
                function () {
                    applyVersionBadge({ status: 'offline', message: 'Check failed' });
                }
            );
        } else {
            setTimeout(checkServerVersion, 250);
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', checkServerVersion);
    } else {
        checkServerVersion();
    }
})();

// =============================================================================
// Custom Tooltip for Server Version Badge (reuses .sb-tooltip styling)
// =============================================================================
(function () {
    const badge = document.getElementById('serverVersionBadge');
    if (!badge) return;

    let tip = null;

    function ensureTip() {
        if (!tip) {
            tip = document.createElement('div');
            tip.className = 'sb-tooltip sb-tooltip-bottom';
            tip.setAttribute('role', 'tooltip');
            document.body.appendChild(tip);
        }
        return tip;
    }

    function positionTip() {
        if (!tip || !tip.classList.contains('show')) return;

        const rect = badge.getBoundingClientRect();
        const tipRect = tip.getBoundingClientRect();
        const margin = 8;

        // If badge is off-screen or inside a hidden/shifted container, hide tooltip
        if (rect.width === 0 || rect.height === 0 || rect.right < 0 || rect.left > window.innerWidth) {
            hideTip();
            return;
        }

        let centerX = rect.left + rect.width / 2;
        const halfWidth = (tipRect.width || 160) / 2;

        // Clamp horizontal center so tooltip stays inside viewport
        const minX = margin + halfWidth;
        const maxX = window.innerWidth - margin - halfWidth;
        if (maxX > minX) {
            centerX = Math.max(minX, Math.min(maxX, centerX));
        } else {
            centerX = window.innerWidth / 2;
        }

        const topY = Math.max(margin, rect.bottom + 10);

        tip.style.left = Math.round(centerX) + 'px';
        tip.style.top = Math.round(topY) + 'px';
    }

    function showTip() {
        const text = badge.getAttribute('data-tooltip') || badge.getAttribute('title');
        if (!text) return;

        if (badge.hasAttribute('title')) {
            badge.setAttribute('data-tooltip', text);
            badge.removeAttribute('title');
        }

        const t = ensureTip();
        t.textContent = text;
        t.classList.add('show');
        positionTip();
        requestAnimationFrame(positionTip);
    }

    function hideTip() {
        if (tip) tip.classList.remove('show');
    }

    badge.addEventListener('mouseenter', showTip);
    badge.addEventListener('mouseleave', hideTip);
    badge.addEventListener('focusin', showTip);
    badge.addEventListener('focusout', hideTip);
    window.addEventListener('scroll', hideTip, true);
    window.addEventListener('resize', () => {
        if (tip && tip.classList.contains('show')) {
            positionTip();
        }
    });

    // Hide tooltip when modals open or user clicks inside a modal
    document.addEventListener('click', (e) => {
        if (e.target && e.target.closest && e.target.closest('.modal, .bnet-modal, [role="dialog"]')) {
            hideTip();
        }
    });
})();



// =============================================================================
// Floating Ticket Widget (Draggable + Bottom-Right Default + Popover)
// =============================================================================
(function () {
    function initFloatingTicketWidget() {
        var widget = document.getElementById('floatingTicketWidget');
        var btn = document.getElementById('floatingTicketBtn');
        var popover = document.getElementById('floatingTicketPopover');
        var closeBtn = document.getElementById('floatingTicketClose');
        if (!widget || !btn || !popover) return;
        if (widget.dataset.ticketInit === '1') return;
        widget.dataset.ticketInit = '1';

        var STORAGE_KEY = 'floatingTicketPos';
        var DEFAULT_OFFSET = window.innerWidth <= 768 ? 10 : 8;
        var drag = null;
        var moved = false;

        // Keep the popover out of the widget's layout so it can be placed separately
        popover.style.setProperty('position', 'fixed', 'important');
        btn.style.touchAction = 'none'; // lets a finger drag it without scrolling the page
        btn.style.cursor = 'grab';
        btn.title = 'Tickets (drag to move)';

        function clamp(value, min, max) {
            return Math.max(min, Math.min(value, max));
        }

        function applyBottomRightDefault() {
            var offset = window.innerWidth <= 768 ? 10 : 8;
            widget.style.setProperty('left', 'auto', 'important');
            widget.style.setProperty('top', 'auto', 'important');
            widget.style.setProperty('right', offset + 'px', 'important');
            widget.style.setProperty('bottom', offset + 'px', 'important');
            if (popover.classList.contains('show')) placePopover();
        }

        // Move the widget so the button's top-left corner lands at (x, y), inside the screen
        function moveTo(x, y) {
            var b = btn.getBoundingClientRect();
            var w = widget.getBoundingClientRect();
            var maxX = Math.max(8, document.documentElement.clientWidth - b.width - 8);
            var maxY = Math.max(8, document.documentElement.clientHeight - b.height - 8);
            x = clamp(x, 8, maxX);
            y = clamp(y, 8, maxY);
            widget.style.setProperty('left', (x - (b.left - w.left)) + 'px', 'important');
            widget.style.setProperty('top', (y - (b.top - w.top)) + 'px', 'important');
            widget.style.setProperty('right', 'auto', 'important');
            widget.style.setProperty('bottom', 'auto', 'important');
            if (popover.classList.contains('show')) placePopover();
        }

        // Open above the button, or below it when there is no room above
        function placePopover() {
            var b = btn.getBoundingClientRect();
            var width = popover.offsetWidth;
            var height = popover.offsetHeight;
            var top = b.top - height - 10;
            if (top < 8) top = b.bottom + 10;
            var left = clamp(b.right - width, 8, document.documentElement.clientWidth - width - 8);
            popover.style.setProperty('left', left + 'px', 'important');
            popover.style.setProperty('top', top + 'px', 'important');
            popover.style.setProperty('right', 'auto', 'important');
            popover.style.setProperty('bottom', 'auto', 'important');
        }

        btn.addEventListener('pointerdown', function (e) {
            if (e.button !== 0) return;
            var b = btn.getBoundingClientRect();
            drag = { startX: e.clientX, startY: e.clientY, offX: e.clientX - b.left, offY: e.clientY - b.top };
            moved = false;
            btn.setPointerCapture(e.pointerId);
        });

        btn.addEventListener('pointermove', function (e) {
            if (!drag) return;
            // Ignore tiny shakes so a normal click still opens the popover
            if (!moved && Math.abs(e.clientX - drag.startX) < 6 && Math.abs(e.clientY - drag.startY) < 6) return;
            moved = true;
            btn.style.cursor = 'grabbing';
            moveTo(e.clientX - drag.offX, e.clientY - drag.offY);
        });

        function endDrag() {
            if (!drag) return;
            drag = null;
            btn.style.cursor = 'grab';
            if (!moved) return;
            var b = btn.getBoundingClientRect();
            try { localStorage.setItem(STORAGE_KEY, JSON.stringify({ x: b.left, y: b.top })); } catch (err) { }
        }
        btn.addEventListener('pointerup', endDrag);
        btn.addEventListener('pointercancel', endDrag);

        function restorePosition() {
            var saved = null;
            try {
                var pos = JSON.parse(localStorage.getItem(STORAGE_KEY));
                if (pos && typeof pos.x === 'number' && typeof pos.y === 'number') {
                    saved = pos;
                }
            } catch (err) { }

            if (saved) {
                moveTo(saved.x, saved.y);
            } else {
                applyBottomRightDefault();
            }
        }

        if (document.readyState === 'complete') {
            restorePosition();
        } else {
            window.addEventListener('load', restorePosition);
        }

        window.addEventListener('resize', function () {
            restorePosition();
            if (popover.classList.contains('show')) placePopover();
        });

        function setOpen(isOpen) {
            popover.classList.toggle('show', isOpen);
            if (isOpen) placePopover();
            btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
        }

        btn.addEventListener('click', function (e) {
            e.stopPropagation();
            // Don't open the popover when the click is just the end of a drag
            if (moved && e.detail !== 0) { moved = false; return; }
            setOpen(!popover.classList.contains('show'));
        });

        if (closeBtn) {
            closeBtn.addEventListener('click', function (e) {
                e.stopPropagation();
                setOpen(false);
            });
        }

        document.addEventListener('click', function (e) {
            if (!widget.contains(e.target)) {
                setOpen(false);
            }
        });

        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                setOpen(false);
            }
        });

        // Ensure default offset constant is referenced cleanly
        void DEFAULT_OFFSET;
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initFloatingTicketWidget);
    } else {
        initFloatingTicketWidget();
    }
})();
