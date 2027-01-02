/**
 * Validates the Client Config form fields, disables submit button, and shows loading indicator
 * @returns {boolean} True if valid, false to cancel ASP.NET postback
 */
function ValidateConfig() {
    var intervalInput = document.querySelector('[id$="TextBox_AutoShutDownInterval"]');
    var inputId = intervalInput ? intervalInput.id : 'TextBox_AutoShutDownInterval';

    var minLoginInput = document.querySelector('[id$="TextBox_MinimumLoginTime"]');
    var minLoginId = minLoginInput ? minLoginInput.id : 'TextBox_MinimumLoginTime';

    var minTransferInput = document.querySelector('[id$="TextBox_MinimumTransferTime"]');
    var minTransferId = minTransferInput ? minTransferInput.id : 'TextBox_MinimumTransferTime';

    var openingTimeInput = document.querySelector('[id$="TextBox_OpeningTime"]');
    var openingTimeId = openingTimeInput ? openingTimeInput.id : 'TextBox_OpeningTime';

    var closingTimeInput = document.querySelector('[id$="TextBox_ClosingTime"]');
    var closingTimeId = closingTimeInput ? closingTimeInput.id : 'TextBox_ClosingTime';

    var warningTimeInput = document.querySelector('[id$="TextBox_WarningTime"]');
    var warningTimeId = warningTimeInput ? warningTimeInput.id : 'TextBox_WarningTime';

    var kioskIdleTimerInput = document.querySelector('[id$="TextBox_KioskIdleTimer"]');
    var kioskIdleTimerId = kioskIdleTimerInput ? kioskIdleTimerInput.id : 'TextBox_KioskIdleTimer';

    var birthdayCreditsInput = document.querySelector('[id$="TextBox_BirthdayCredits"]');
    var loginPenaltyMinInput = document.querySelector('[id$="TextBox_LoginPenaltyMinimumMinutes"]');
    var loginPenaltyDedInput = document.querySelector('[id$="TextBox_LoginPenaltyDeductionMinutes"]');

    var isValidInterval = requiredValidation(inputId);
    if (!isValidInterval) {
        ShowAlert('Please enter an auto shutdown interval.');
        return false;
    }

    var isValidMinLogin = requiredValidation(minLoginId);
    if (!isValidMinLogin) {
        ShowAlert('Please enter the minimum login time.');
        return false;
    }

    var isValidMinTransfer = requiredValidation(minTransferId);
    if (!isValidMinTransfer) {
        ShowAlert('Please enter the minimum transfer time.');
        return false;
    }

    var isValidOpeningTime = requiredValidation(openingTimeId);
    if (!isValidOpeningTime) {
        ShowAlert('Please enter the opening time.');
        return false;
    }

    var isValidClosingTime = requiredValidation(closingTimeId);
    if (!isValidClosingTime) {
        ShowAlert('Please enter the closing time.');
        return false;
    }

    var isValidWarningTime = requiredValidation(warningTimeId);
    if (!isValidWarningTime) {
        ShowAlert('Please enter the warning time before closing.');
        return false;
    }

    var isValidKioskIdleTimer = requiredValidation(kioskIdleTimerId);
    if (!isValidKioskIdleTimer) {
        ShowAlert('Please enter the kiosk idle timer.');
        return false;
    }

    // Ensure the kiosk idle timer minimum value is at least 5
    if (kioskIdleTimerInput) {
        var idleVal = parseInt(kioskIdleTimerInput.value.trim(), 10);
        if (isNaN(idleVal) || idleVal < 5) {
            ShowAlert('Kiosk Idle Timer must be at least 5 seconds.');
            kioskIdleTimerInput.focus();
            return false;
        }
    }

    // Optional: Auto-fill '0' if left completely blank before submitting
    if (birthdayCreditsInput && birthdayCreditsInput.value.trim() === '') {
        birthdayCreditsInput.value = '0';
    }
    if (loginPenaltyMinInput && loginPenaltyMinInput.value.trim() === '') {
        loginPenaltyMinInput.value = '0';
    }
    if (loginPenaltyDedInput && loginPenaltyDedInput.value.trim() === '') {
        loginPenaltyDedInput.value = '0';
    }

    disableActionButtons('submit');
    return true;
}

/**
 * Toggles visibility of the Login Bypass password field
 */
function toggleBypassPasswordVisibility(btn) {
    var pwdInput = document.querySelector('[id$="TextBox_LoginBypassPassword"]');
    if (!pwdInput) return;

    var isHidden = pwdInput.getAttribute('type') === 'password';
    pwdInput.setAttribute('type', isHidden ? 'text' : 'password');

    if (btn) {
        var icon = btn.querySelector('i');
        if (icon) {
            icon.className = isHidden ? 'fa-solid fa-eye-slash' : 'fa-solid fa-eye';
        }
    }
}

/**
 * Resets Login Bypass username and password inputs to their default values
 */
function resetBypassDefaults() {
    var userInput = document.querySelector('[id$="TextBox_LoginBypassUsername"]');
    var pwdInput = document.querySelector('[id$="TextBox_LoginBypassPassword"]');

    if (userInput) {
        userInput.value = 'BNetAdmin';
    }
    if (pwdInput) {
        pwdInput.value = '@12345';
    }
}

/**
 * Disables action buttons and displays a loading state while patching the database
 * @returns {boolean} True to allow ASP.NET postback
 */
function startPatchDatabase() {
    disableActionButtons('patch');
    return true;
}

function disableActionButtons(activeAction) {
    var submitBtn = document.querySelector('[id$="LinkButton_Submit"]');
    var patchBtn = document.querySelector('[id$="LinkButton_PatchDB"]');

    if (submitBtn) {
        submitBtn.classList.add('disabled');
        submitBtn.style.pointerEvents = 'none';
        if (activeAction === 'submit') {
            submitBtn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Saving...';
        }
    }

    if (patchBtn) {
        patchBtn.classList.add('disabled');
        patchBtn.style.pointerEvents = 'none';
        if (activeAction === 'patch') {
            patchBtn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Patching DB...';
        }
    }
}

function restoreActionButtons() {
    var submitBtn = document.querySelector('[id$="LinkButton_Submit"]');
    var patchBtn = document.querySelector('[id$="LinkButton_PatchDB"]');

    if (submitBtn) {
        submitBtn.classList.remove('disabled');
        submitBtn.style.pointerEvents = 'auto';
        submitBtn.innerHTML = '<i class="fa fa-save"></i> Save Configuration';
    }

    if (patchBtn) {
        patchBtn.classList.remove('disabled');
        patchBtn.style.pointerEvents = 'auto';
        patchBtn.innerHTML = '<i class="fa fa-database"></i> Patch Database';
    }
}

if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    var prm = Sys.WebForms.PageRequestManager.getInstance();

    // Triggered when an async postback finishes (success or error)
    prm.add_endRequest(function (sender, args) {
        restoreActionButtons();
    });
}

// Function to switch active configuration tabs
function switchConfigTab(evt, tabId) {
    var panes = document.querySelectorAll('.config-tab-pane');
    panes.forEach(function (pane) {
        pane.classList.remove('active');
    });

    var buttons = document.querySelectorAll('.config-tab-btn');
    buttons.forEach(function (btn) {
        btn.classList.remove('active');
    });

    var targetPane = document.getElementById(tabId);
    if (targetPane) {
        targetPane.classList.add('active');
    }

    if (evt && evt.currentTarget) {
        evt.currentTarget.classList.add('active');
    }

    // Save active tab ID to the hidden field for postback retention
    var hf = document.querySelector('[id$="hfActiveTab"]');
    if (hf) {
        hf.value = tabId;
    }
}

// Re-bind tab functionality and restore active tab after ASP.NET AJAX UpdatePanel postbacks
if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    Sys.WebForms.PageRequestManager.getInstance().add_pageLoaded(function () {
        restoreActionButtons();
        initConfigTabsDragScroll();
        var hf = document.querySelector('[id$="hfActiveTab"]');
        if (hf && hf.value) {
            var activeTabId = hf.value;
            var targetPane = document.getElementById(activeTabId);

            if (targetPane) {
                document.querySelectorAll('.config-tab-pane').forEach(function (p) { p.classList.remove('active'); });
                document.querySelectorAll('.config-tab-btn').forEach(function (b) { b.classList.remove('active'); });

                targetPane.classList.add('active');

                document.querySelectorAll('.config-tab-btn').forEach(function (btn) {
                    var onClickAttr = btn.getAttribute('onclick');
                    if (onClickAttr && onClickAttr.indexOf(activeTabId) !== -1) {
                        btn.classList.add('active');
                    }
                });
            }
        }
    });
}



function initConfigTabsDragScroll(root = document) {
    root.querySelectorAll('.config-tabs').forEach((tabs) => {
        if (tabs.dataset.dragBound === '1') return;
        tabs.dataset.dragBound = '1';

        let isPointerDown = false;
        let isDragging = false;
        let startX = 0;
        let startScrollLeft = 0;
        let suppressClick = false;

        tabs.addEventListener('pointerdown', (e) => {
            if (e.pointerType !== 'mouse' || e.button !== 0) return;
            isPointerDown = true;
            isDragging = false;
            suppressClick = false;
            startX = e.clientX;
            startScrollLeft = tabs.scrollLeft;
        });

        window.addEventListener('pointermove', (e) => {
            if (!isPointerDown) return;
            const deltaX = e.clientX - startX;

            if (!isDragging && Math.abs(deltaX) > 6) {
                isDragging = true;
                suppressClick = true;
                tabs.classList.add('is-dragging');
            }

            if (isDragging) {
                tabs.scrollLeft = startScrollLeft - deltaX;
            }
        });

        const endDrag = () => {
            if (!isPointerDown) return;
            isPointerDown = false;
            tabs.classList.remove('is-dragging');
            if (suppressClick) {
                setTimeout(() => { suppressClick = false; }, 0);
            }
        };

        window.addEventListener('pointerup', endDrag);
        window.addEventListener('pointercancel', endDrag);

        tabs.addEventListener('click', (e) => {
            if (suppressClick) {
                e.preventDefault();
                e.stopPropagation();
            }
        }, true);

        // Optional: mouse wheel up/down pans tabs left/right when overflowing
        tabs.addEventListener('wheel', (e) => {
            if (tabs.scrollWidth <= tabs.clientWidth) return;
            if (Math.abs(e.deltaY) > Math.abs(e.deltaX)) {
                tabs.scrollLeft += e.deltaY;
                e.preventDefault();
            }
        }, { passive: false });
    });
}