function updatePointsPreview() {
    var pointsInput = document.querySelector('[id$="TextBox_Points"]');
    var typeSelect = document.querySelector('[id$="DropDownList_Type"]');
    var currentPointsLabel = document.querySelector('[id$="Label_CurrentPoints"]');
    var displayAdjustment = document.getElementById('display_PointsAdjustment');
    var displayProjected = document.getElementById('display_ProjectedPoints');

    var enteredPoints = pointsInput ? (parseFloat(pointsInput.value) || 0) : 0;
    if (enteredPoints < 0) enteredPoints = 0;

    var isDeduction = typeSelect && typeSelect.value === 'Deduction';
    var currentPoints = 0;

    if (currentPointsLabel) {
        var match = currentPointsLabel.innerText.match(/-?\d+(\.\d+)?/);
        if (match) {
            currentPoints = parseFloat(match[0]) || 0;
        }
    }

    var signedAdjustment = isDeduction ? -Math.abs(enteredPoints) : Math.abs(enteredPoints);
    var projectedPoints = currentPoints + signedAdjustment;

    if (displayAdjustment) {
        var prefix = signedAdjustment > 0 ? "+" : "";
        displayAdjustment.innerText = prefix + signedAdjustment + " Points";
        displayAdjustment.style.color = isDeduction ? "#ef4444" : "var(--primary)";
    }

    if (displayProjected) {
        displayProjected.innerText = projectedPoints.toFixed(2) + " Points";
        displayProjected.style.color = projectedPoints < 0 ? "#ef4444" : "#10b981";
    }
}

// Quick +/- button handler for UI buttons (adapted from UserTopUp.js)
function adjustPointsQuick(delta) {
    var pointsInput = document.querySelector('[id$="TextBox_Points"]');
    if (!pointsInput) return;

    var current = parseFloat(pointsInput.value) || 0;
    var next = Math.max(0, current + delta);
    pointsInput.value = next;
    updatePointsPreview();
}

function ValidatePoints() {
    var pointsInput = document.querySelector('[id$="TextBox_Points"]');
    var errors = [];

    if (!pointsInput || parseFloat(pointsInput.value) <= 0) {
        errors.push('Please enter a valid points value.');
    }

    if (errors.length > 0) {
        if (typeof ShowAlert === 'function') {
            ShowAlert(errors);
        } else {
            alert(errors.join('\n'));
        }
        return false;
    }

    disablePointsSubmitButton();
    return true;
}

function disablePointsSubmitButton() {
    var btn = document.querySelector('[id$="LinkButton_Submit"]');
    if (btn) {
        btn.classList.add('disabled');
        btn.style.pointerEvents = 'none';
        btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Saving...';
    }
}

if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    var prm = Sys.WebForms.PageRequestManager.getInstance();

    prm.add_pageLoaded(function (sender, args) {
        var panelsUpdated = args.get_panelsUpdated();
        if (panelsUpdated.length > 0) {
            updatePointsPreview();
        }
    });

    prm.add_endRequest(function (sender, args) {
        var btn = document.querySelector('[id$="LinkButton_Submit"]');
        if (btn) {
            btn.classList.remove('disabled');
            btn.style.pointerEvents = 'auto';
            btn.innerHTML = '<i class="fa fa-save"></i> Save Changes';
        }
        updatePointsPreview();
    });
}

document.addEventListener('DOMContentLoaded', function () {
    updatePointsPreview();
});