(function () {
    const sliceColors = [
        "#2563eb", "#0d9488", "#d97706", "#7c3aed",
        "#db2777", "#16a34a", "#ea580c", "#4f46e5"
    ];

    const STORAGE_KEY = "bnet_spinwheel_settings_v1";
    const SLICE_MULTIPLIERS = [0.50, 0.75, 1.00, 1.25, 1.50, 2.00];

    let currentRotation = 0;
    let isSpinning = false;
    let activeSlices = null;
    let savedTableScrollTop = 0;
    let savedTableScrollLeft = 0;

    function ids() {
        return window.bnetSpinIds || {};
    }

    function isDarkTheme() {
        return document.documentElement.getAttribute("data-theme") === "dark" ||
            document.body.getAttribute("data-theme") === "dark";
    }

    function readLocalStorage() {
        try {
            const raw = localStorage.getItem(STORAGE_KEY);
            return raw ? JSON.parse(raw) : null;
        } catch {
            return null;
        }
    }

    function writeLocalStorage(data) {
        try {
            localStorage.setItem(STORAGE_KEY, JSON.stringify(data));
        } catch {
            // Ignore storage errors
        }
    }

    function parseTopUpAmount(text) {
        if (!text) return 0;
        const cleaned = String(text).replace(/[^0-9.-]+/g, "");
        const val = parseFloat(cleaned);
        return Number.isFinite(val) ? val : 0;
    }

    function calculatePoints(totalTopUp, percent) {
        if (!totalTopUp || totalTopUp <= 0) return 1;
        const raw = totalTopUp * (percent / 100);
        return Math.max(1, Math.round(raw));
    }

    function buildSlicesFromPoints(basePoints) {
        return SLICE_MULTIPLIERS.map(function (mult) {
            return Math.max(1, Math.round(basePoints * mult));
        });
    }

    function getCalculatedPointsElement() {
        const byId = ids().calculatedPointsId ? document.getElementById(ids().calculatedPointsId) : null;
        if (byId) return byId;
        return document.getElementById("BNet_Label_CalculatedPoints") ||
            document.querySelector('[id$="_Label_CalculatedPoints"]');
    }

    function getMemberTableWrap() {
        return document.querySelector(".bnet-member-table-wrap");
    }

    function captureTableScrollPosition() {
        const wrap = getMemberTableWrap();
        if (!wrap) return;
        savedTableScrollTop = wrap.scrollTop;
        savedTableScrollLeft = wrap.scrollLeft;
    }

    window.bnetRestoreTableScroll = function () {
        const wrap = getMemberTableWrap();
        if (!wrap) return;
        const top = savedTableScrollTop;
        const left = savedTableScrollLeft;
        wrap.scrollTop = top;
        wrap.scrollLeft = left;
        requestAnimationFrame(function () {
            const currentWrap = getMemberTableWrap();
            if (currentWrap) {
                currentWrap.scrollTop = top;
                currentWrap.scrollLeft = left;
            }
        });
    };

    function bindScrollTracker() {
        const wrap = getMemberTableWrap();
        if (!wrap || wrap.dataset.bnetScrollTracked === "true") return;
        wrap.dataset.bnetScrollTracked = "true";
        wrap.addEventListener("scroll", function () {
            savedTableScrollTop = wrap.scrollTop;
            savedTableScrollLeft = wrap.scrollLeft;
        }, { passive: true });
    }

    function getSelectedMemberValue() {
        const hfMember = ids().selectedMemberHiddenId
            ? document.getElementById(ids().selectedMemberHiddenId)
            : null;
        if (hfMember && hfMember.value && hfMember.value.trim()) {
            return hfMember.value.trim();
        }

        const checkedBox = document.querySelector('.bnet-row-checkbox input[type="checkbox"]:checked');
        if (checkedBox) {
            const attrMember = checkedBox.getAttribute("data-member");
            if (attrMember && attrMember.trim()) return attrMember.trim();
        }

        return "";
    }

    window.bnetSyncRowHighlight = function () {
        const selectedMember = getSelectedMemberValue().toLowerCase();
        const rows = document.querySelectorAll(".bnet-member-select-table tr.bnet-selectable-row");

        rows.forEach(function (row) {
            const chk = row.querySelector('.bnet-row-checkbox input[type="checkbox"]');
            const rowMember = (
                (chk && chk.getAttribute("data-member")) ||
                (row.querySelector('[id$="_Label_MemberName"]') && row.querySelector('[id$="_Label_MemberName"]').textContent) ||
                ""
            ).trim().toLowerCase();

            const isSelected = Boolean(chk && chk.checked) ||
                (Boolean(selectedMember) && Boolean(rowMember) && rowMember === selectedMember);

            row.classList.toggle("bnet-row-selected", isSelected);
        });
    };

    window.bnetHandleRowClick = function (evt, rowEl, checkboxId) {
        if (!rowEl) return;

        captureTableScrollPosition();

        const target = evt ? evt.target : null;
        const chk = checkboxId
            ? document.getElementById(checkboxId)
            : rowEl.querySelector('.bnet-row-checkbox input[type="checkbox"]');

        if (!chk || chk.disabled) return;

        // If the user clicked directly on the checkbox input, let its change/postback fire naturally
        if (target && (target.id === chk.id || target.type === "checkbox" || target.closest(".bnet-row-checkbox input[type=\"checkbox\"]"))) {
            return;
        }

        if (evt) {
            evt.preventDefault();
            evt.stopPropagation();
        }

        chk.checked = !chk.checked;

        const memberName = (chk.getAttribute("data-member") || "").trim();
        const hfMember = ids().selectedMemberHiddenId
            ? document.getElementById(ids().selectedMemberHiddenId)
            : null;
        if (hfMember) {
            hfMember.value = chk.checked ? memberName : "";
        }

        window.bnetSyncRowHighlight();
        window.bnetPersistSettings();

        if (typeof __doPostBack === "function" && chk.name) {
            __doPostBack(chk.name, "");
        } else {
            chk.dispatchEvent(new Event("change", { bubbles: true }));
        }
    };

    window.bnetSyncFromPercent = function () {
        const ddlFloor = ids().floorPercentId ? document.getElementById(ids().floorPercentId) : null;
        const topUpEl = ids().selectedTopUpId ? document.getElementById(ids().selectedTopUpId) : null;
        const calcEl = getCalculatedPointsElement();

        if (!ddlFloor) return;

        const pct = parseInt(ddlFloor.value, 10);
        if (!Number.isFinite(pct) || pct < 1) return;

        const selectedMember = getSelectedMemberValue();
        if (!selectedMember) {
            if (calcEl) calcEl.textContent = "0 pts";
            window.bnetSetSlices([5, 8, 10, 13, 15, 20]);
            window.bnetDrawWheel(currentRotation);
            window.bnetPersistSettings();
            return;
        }

        const totalTopUp = parseTopUpAmount(topUpEl ? topUpEl.textContent : "0");
        const calcPoints = calculatePoints(totalTopUp, pct);

        if (calcEl) {
            calcEl.textContent = calcPoints + " pts";
        }

        const newSlices = buildSlicesFromPoints(calcPoints);
        window.bnetSetSlices(newSlices);
        window.bnetDrawWheel(currentRotation);
        window.bnetPersistSettings();
    };

    window.bnetSetSlices = function (slicesArray) {
        if (Array.isArray(slicesArray) && slicesArray.length > 0) {
            activeSlices = slicesArray.map(function (n) {
                const num = Number(n);
                return Number.isFinite(num) && num > 0 ? num : 1;
            });
            const el = ids().slicesId ? document.getElementById(ids().slicesId) : null;
            if (el) {
                el.value = JSON.stringify(activeSlices);
            }
        }
    };

    window.bnetPersistSettings = function () {
        const ddlType = ids().userTypeId ? document.getElementById(ids().userTypeId) : null;
        const txtRange = ids().dateRangeId ? document.getElementById(ids().dateRangeId) : null;
        const ddlFloor = ids().floorPercentId ? document.getElementById(ids().floorPercentId) : null;
        const selectedMember = getSelectedMemberValue();

        writeLocalStorage({
            userType: ddlType ? ddlType.value : "ALL",
            dateRange: txtRange ? txtRange.value : "",
            floorPercent: ddlFloor ? ddlFloor.value : "1",
            selectedMember: selectedMember,
            pickedMembers: selectedMember ? [selectedMember] : [],
            slices: getSlices(),
            rotation: currentRotation
        });
    };

    function restoreSavedRotation() {
        const saved = readLocalStorage();
        if (saved && typeof saved.rotation === "number" && !Number.isNaN(saved.rotation)) {
            currentRotation = saved.rotation;
            window.bnetCurrentRotation = currentRotation;
        }
    }

    function getSlices() {
        const el = ids().slicesId ? document.getElementById(ids().slicesId) : null;
        if (el && el.value) {
            try {
                const parsed = JSON.parse(el.value);
                if (Array.isArray(parsed) && parsed.length > 0) {
                    activeSlices = parsed;
                    return parsed;
                }
            } catch {
                // Fall through
            }
        }

        if (Array.isArray(activeSlices) && activeSlices.length > 0) {
            return activeSlices;
        }

        return [5, 8, 10, 13, 15, 20];
    }

    window.bnetCurrentRotation = currentRotation;

    window.bnetDrawWheel = function (rotationRad) {
        const canvas = document.getElementById("bnetSpinCanvas");
        if (!canvas) return;
        const ctx = canvas.getContext("2d");
        const slices = getSlices();
        const count = slices.length;
        const arc = (Math.PI * 2) / count;
        const cx = canvas.width / 2;
        const cy = canvas.height / 2;
        const radius = Math.min(cx, cy) - 10;
        const dark = isDarkTheme();

        ctx.clearRect(0, 0, canvas.width, canvas.height);

        for (let i = 0; i < count; i++) {
            const startAngle = rotationRad + i * arc;
            const endAngle = startAngle + arc;

            ctx.beginPath();
            ctx.moveTo(cx, cy);
            ctx.arc(cx, cy, radius, startAngle, endAngle);
            ctx.closePath();
            ctx.fillStyle = sliceColors[i % sliceColors.length];
            ctx.fill();

            ctx.lineWidth = 2;
            ctx.strokeStyle = dark ? "#151515" : "#ffffff";
            ctx.stroke();

            ctx.save();
            ctx.translate(cx, cy);
            ctx.rotate(startAngle + arc / 2);
            ctx.textAlign = "right";
            ctx.fillStyle = "#ffffff";
            ctx.font = "bold 16px Segoe UI, Arial, sans-serif";
            ctx.fillText(slices[i] + " pts", radius - 18, 6);
            ctx.restore();
        }
    };

    function triggerPointsModal(payload) {
        window.__bnetPendingPointsModal = payload;
        if (typeof window.openSpinWheelPointsModal === "function") {
            window.openSpinWheelPointsModal(payload);
        }
    }

    window.bnetStartSpin = function () {
        if (isSpinning) return;

        const selectedMember = getSelectedMemberValue();
        const banner = document.getElementById("bnetSpinResultBanner");

        if (!selectedMember) {
            if (banner) {
                banner.innerHTML = "<span class='bnet-badge-status yellow'>Please select 1 member from the table before spinning.</span>";
            }
            return;
        }

        const slices = getSlices();
        const winningSliceIndex = Math.floor(Math.random() * slices.length);
        const wonPoints = slices[winningSliceIndex];

        isSpinning = true;
        const spinBtn = document.getElementById("Button_SpinNow");
        if (spinBtn) spinBtn.disabled = true;

        const count = slices.length;
        const arc = (Math.PI * 2) / count;

        const sliceCenter = winningSliceIndex * arc + arc / 2;
        const targetMod = ((-Math.PI / 2 - sliceCenter) % (Math.PI * 2) + Math.PI * 2) % (Math.PI * 2);
        const currentMod = ((currentRotation % (Math.PI * 2)) + Math.PI * 2) % (Math.PI * 2);
        let delta = targetMod - currentMod;
        if (delta < 0) delta += Math.PI * 2;

        const extraSpins = 6 * Math.PI * 2;
        const startRotation = currentRotation;
        const finalRotation = startRotation + extraSpins + delta;
        const duration = 3600;
        const startTime = performance.now();

        function easeOutCubic(t) {
            return 1 - Math.pow(1 - t, 3);
        }

        function animate(now) {
            const elapsed = now - startTime;
            const progress = Math.min(elapsed / duration, 1);
            currentRotation = startRotation + (finalRotation - startRotation) * easeOutCubic(progress);
            window.bnetCurrentRotation = currentRotation;
            window.bnetDrawWheel(currentRotation);

            if (progress < 1) {
                requestAnimationFrame(animate);
            } else {
                isSpinning = false;
                if (spinBtn) spinBtn.disabled = false;

                window.bnetPersistSettings();

                const wonPointsEl = ids().wonPointsId ? document.getElementById(ids().wonPointsId) : null;
                const wonMemberEl = ids().wonMemberId ? document.getElementById(ids().wonMemberId) : null;
                const userIdEl = ids().selectedUserId ? document.getElementById(ids().selectedUserId) : null;
                const roleEl = ids().selectedRole ? document.getElementById(ids().selectedRole) : null;

                if (wonPointsEl) wonPointsEl.value = wonPoints;
                if (wonMemberEl) wonMemberEl.value = selectedMember;

                triggerPointsModal({
                    userId: userIdEl ? userIdEl.value : "",
                    memberName: selectedMember,
                    role: roleEl && roleEl.value ? roleEl.value : "MEMBER",
                    points: wonPoints,
                    description: "Spin Wheel Points"
                });

                if (ids().commitUniqueId && typeof __doPostBack === "function") {
                    __doPostBack(ids().commitUniqueId, "");
                }
            }
        }

        requestAnimationFrame(animate);
    };

    function attachPercentListener() {
        const ddlFloor = ids().floorPercentId ? document.getElementById(ids().floorPercentId) : null;
        if (ddlFloor && !ddlFloor.dataset.bnetPercentBound) {
            ddlFloor.dataset.bnetPercentBound = "true";
            ddlFloor.addEventListener("change", function () {
                window.bnetSyncFromPercent();
            });
        }
    }

    function bindEvents() {
        const onReadyOrRefresh = function () {
            restoreSavedRotation();
            bindScrollTracker();
            attachPercentListener();
            window.bnetSyncRowHighlight();
            window.bnetRestoreTableScroll();
            window.bnetPersistSettings();
            window.bnetDrawWheel(currentRotation);

            if (window.__bnetPendingPointsModal && typeof window.openSpinWheelPointsModal === "function") {
                const pending = window.__bnetPendingPointsModal;
                window.__bnetPendingPointsModal = null;
                window.openSpinWheelPointsModal(pending);
            }
        };

        document.addEventListener("DOMContentLoaded", onReadyOrRefresh);

        const observer = new MutationObserver(function () {
            window.bnetDrawWheel(currentRotation);
        });
        observer.observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
        if (document.body) {
            observer.observe(document.body, { attributes: true, attributeFilter: ["data-theme"] });
        }

        if (typeof Sys !== "undefined" && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            const prm = Sys.WebForms.PageRequestManager.getInstance();
            if (!prm._bnetScrollBound) {
                prm._bnetScrollBound = true;
                prm.add_beginRequest(function () {
                    captureTableScrollPosition();
                });
                prm.add_endRequest(onReadyOrRefresh);
            }
        }
    }

    bindEvents();
})();