// =============================================================================
// BNetAlert Notification System
// =============================================================================
class BNetAlert {
    static _ensureElements() {
        let backdrop = document.getElementById('bnet-alert-backdrop');
        if (!backdrop) {
            backdrop = document.createElement('div');
            backdrop.id = 'bnet-alert-backdrop';
            backdrop.className = 'bnet-alert-backdrop';
            document.body.appendChild(backdrop);
        }

        let alertBox = document.getElementById('bnet-alert-box');
        if (!alertBox) {
            alertBox = document.createElement('div');
            alertBox.id = 'bnet-alert-box';
            alertBox.className = 'bnet-alert-box';
            alertBox.setAttribute('role', 'alert');
            alertBox.setAttribute('aria-live', 'assertive');
            document.body.appendChild(alertBox);
        }

        return { backdrop, alertBox };
    }

    static show(message, type = 'error', duration = 5000) {
        const { backdrop, alertBox } = this._ensureElements();

        // Clear existing hide timer if triggered rapidly
        if (alertBox._hideTimer) {
            clearTimeout(alertBox._hideTimer);
            alertBox._hideTimer = null;
        }

        // Reset variant classes
        alertBox.className = 'bnet-alert-box';

        let iconClass = 'fa-triangle-exclamation';
        if (type === 'success') {
            alertBox.classList.add('bnet-alert-success');
            iconClass = 'fa-circle-check';
        } else if (type === 'warning') {
            alertBox.classList.add('bnet-alert-warning');
            iconClass = 'fa-triangle-exclamation';
        } else if (type === 'info') {
            alertBox.classList.add('bnet-alert-info');
            iconClass = 'fa-circle-info';
        } else {
            alertBox.classList.add('bnet-alert-error');
        }

        // Build structure cleanly
        alertBox.innerHTML = '';

        const iconEl = document.createElement('i');
        iconEl.className = `fa-solid ${iconClass} bnet-alert-icon`;

        const contentEl = document.createElement('div');
        contentEl.className = 'bnet-alert-content';

        if (Array.isArray(message)) {
            const listEl = document.createElement('ul');
            listEl.className = 'bnet-alert-list';
            message.forEach((msg) => {
                const li = document.createElement('li');
                li.textContent = msg;
                listEl.appendChild(li);
            });
            contentEl.appendChild(listEl);
        } else {
            const spanEl = document.createElement('span');
            spanEl.textContent = message;
            contentEl.appendChild(spanEl);
        }

        const closeBtn = document.createElement('button');
        closeBtn.type = 'button';
        closeBtn.className = 'bnet-alert-close';
        closeBtn.setAttribute('aria-label', 'Close alert');
        closeBtn.innerHTML = '&times;';
        closeBtn.addEventListener('click', () => BNetAlert.hide());

        alertBox.appendChild(iconEl);
        alertBox.appendChild(contentEl);
        alertBox.appendChild(closeBtn);

        requestAnimationFrame(() => {
            backdrop.classList.add('show');
            alertBox.classList.add('show');
        });

        if (duration && duration > 0) {
            alertBox._hideTimer = setTimeout(() => {
                BNetAlert.hide();
            }, duration);
        }
    }

    static hide() {
        const backdrop = document.getElementById('bnet-alert-backdrop');
        const alertBox = document.getElementById('bnet-alert-box');

        if (alertBox && alertBox._hideTimer) {
            clearTimeout(alertBox._hideTimer);
            alertBox._hideTimer = null;
        }

        if (alertBox) {
            alertBox.classList.remove('show');
        }
        if (backdrop) {
            backdrop.classList.remove('show');
        }
    }
}

// Backward compatibility alias for legacy calls
function ShowAlert(message, type = 'error', duration = 5000) {
    BNetAlert.show(message, type, duration);
}