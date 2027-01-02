// Theme Switcher & FontAwesome 
document.getElementById('themeToggle').addEventListener('click', function () {
    var currentTheme = document.documentElement.getAttribute('data-theme') || 'dark';
    var newTheme = currentTheme === 'dark' ? 'light' : 'dark';

    document.documentElement.setAttribute('data-theme', newTheme);
    localStorage.setItem('theme', newTheme);

    var icon = this.querySelector('i');
    icon.className = newTheme === 'dark' ? 'fa fa-sun' : 'fa fa-moon';
});

// Initialize theme icon state on load
(function () {
    var currentTheme = localStorage.getItem('theme') || 'dark';
    var icon = document.querySelector('#themeToggle i');
    if (icon) {
        icon.className = currentTheme === 'dark' ? 'fa fa-sun' : 'fa fa-moon';
    }
})();


// Disable right-click context menu
document.addEventListener('contextmenu', function (e) {
    e.preventDefault();
});

// Disable keyboard shortcuts for Inspect Element / DevTools
document.addEventListener('keydown', function (e) {
    // Prevent F12
    if (e.key === 'F12') {
        e.preventDefault();
    }
    // Prevent Ctrl+Shift+I, Ctrl+Shift+J, Ctrl+Shift+C
    if (e.ctrlKey && e.shiftKey && (e.key === 'I' || e.key === 'i' || e.key === 'J' || e.key === 'j' || e.key === 'C' || e.key === 'c')) {
        e.preventDefault();
    }
    // Prevent Ctrl+U (View Source)
    if (e.ctrlKey && (e.key === 'U' || e.key === 'u')) {
        e.preventDefault();
    }
});


function NumberOnly(e) {
    e.value = e.value.replace(/\D/g, '');
    e.value = e.value.replace(/^0+/, '');
}


// Voucher Code Auto-Formatter (XXX-XXX-XXX)
function formatVoucherInput(input) {
    if (!input) return;

    // Strip non-alphanumeric characters, uppercase, and cap at 9 chars (3 groups of 3)
    var raw = (input.value || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 9);
    var parts = raw.match(/.{1,3}/g) || [];
    var formatted = parts.join('-');

    if (input.value !== formatted) {
        input.value = formatted;
    }
}

function attachVoucherFormatter() {
    var voucherInput = document.querySelector('[id$="txtVoucherCode"]');
    if (!voucherInput || voucherInput.dataset.voucherFormattedBound === 'true') {
        return;
    }

    voucherInput.dataset.voucherFormattedBound = 'true';
    voucherInput.setAttribute('maxlength', '11');
    voucherInput.setAttribute('autocomplete', 'off');
    voucherInput.setAttribute('spellcheck', 'false');

    // Format any pre-filled value immediately
    formatVoucherInput(voucherInput);

    voucherInput.addEventListener('input', function () {
        var el = this;
        var prevVal = el.value;
        var prevPos = el.selectionStart !== null ? el.selectionStart : prevVal.length;

        // Count alphanumeric chars before the cursor so caret stays natural when pasting/editing
        var charsBeforeCaret = prevVal.slice(0, prevPos).replace(/[^A-Z0-9]/gi, '').length;

        formatVoucherInput(el);

        if (typeof el.setSelectionRange === 'function') {
            var newPos = 0;
            var seen = 0;
            for (var i = 0; i < el.value.length; i++) {
                if (seen >= charsBeforeCaret) break;
                newPos++;
                if (/[A-Z0-9]/.test(el.value[i])) {
                    seen++;
                }
            }
            // If cursor lands right after a hyphen and user is typing forward, keep it clean
            if (el.value[newPos - 1] === '-' && charsBeforeCaret % 3 === 0 && prevPos === prevVal.length) {
                newPos = el.value.length;
            }
            el.setSelectionRange(newPos, newPos);
        }
    });

    voucherInput.addEventListener('paste', function () {
        var el = this;
        setTimeout(function () {
            formatVoucherInput(el);
            if (typeof el.setSelectionRange === 'function') {
                var end = el.value.length;
                el.setSelectionRange(end, end);
            }
        }, 0);
    });
}

attachVoucherFormatter();

if (window.Sys && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
        attachVoucherFormatter();
    });
}