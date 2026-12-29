/**
 * Validates the Ticket Creation form fields, disables submit button, and shows loading indicator
 * @returns {boolean} True if valid, false to cancel ASP.NET postback
 */
function Validate() {
    var titleInput = document.querySelector('[id$="TextBox_Title"]');
    var titleId = titleInput ? titleInput.id : 'TextBox_Title';

    var bodyInput = document.querySelector('[id$="TextBox_Body"]');
    var bodyId = bodyInput ? bodyInput.id : 'TextBox_Body';

    var isValidTitle = requiredValidation(titleId);
    if (!isValidTitle) {
        ShowAlert('Please enter a ticket title.');
        return false;
    }

    var isValidBody = requiredValidation(bodyId);
    if (!isValidBody) {
        ShowAlert('Please enter a description.');
        return false;
    }

    // Disable button and add loading spinner upon successful client-side validation
    disableSubmitButton();
    return true;
}

function disableSubmitButton() {
    var btn = document.querySelector('[id$="Button_CreateTicket"]');
    if (btn) {
        btn.classList.add('disabled');
        btn.style.pointerEvents = 'none';
        btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Submitting...';
    }
}

if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
    var prm = Sys.WebForms.PageRequestManager.getInstance();

    // Triggered after UpdatePanel content updates
    prm.add_pageLoaded(function (sender, args) {
        var panelsUpdated = args.get_panelsUpdated();
        if (panelsUpdated.length > 0) {
            // Re-disable button during redirect window if needed
            disableSubmitButton();
        }
    });

    // Triggered when an async postback finishes (success or error)
    prm.add_endRequest(function (sender, args) {
        var btn = document.querySelector('[id$="Button_CreateTicket"]');
        if (btn) {
            btn.classList.remove('disabled');
            btn.style.pointerEvents = 'auto';
            btn.innerHTML = '<i class="fa fa-save"></i>Submit Ticket'; // Restore original text/HTML
        }
    });
}

(function () {
    var input = document.querySelector('[id$="FileUpload_Images"]');
    var dropzone = document.getElementById('tktDropzone');
    var bar = document.getElementById('tktPreviewBar');
    var countEl = document.getElementById('tktFileCount');
    var grid = document.getElementById('tktPreviewGrid');
    var clearBtn = document.getElementById('tktClearFilesBtn');
    if (!input || !dropzone || !grid) return;

    function renderPreviews(files) {
        grid.innerHTML = '';
        if (!files || files.length === 0) {
            if (bar) bar.classList.remove('has-files');
            return;
        }

        if (bar) bar.classList.add('has-files');
        if (countEl) countEl.textContent = files.length + (files.length === 1 ? ' image selected' : ' images selected');

        Array.prototype.forEach.call(files, function (file) {
            if (!file.type || file.type.indexOf('image/') !== 0) return;

            var card = document.createElement('div');
            card.className = 'tkt-thumb';

            var img = document.createElement('img');
            img.alt = file.name;
            img.src = URL.createObjectURL(file);
            img.onload = function () { URL.revokeObjectURL(img.src); };

            var cap = document.createElement('div');
            cap.className = 'tkt-thumb-caption';
            cap.textContent = file.name + ' (' + Math.max(1, Math.round(file.size / 1024)) + ' KB)';

            card.appendChild(img);
            card.appendChild(cap);
            grid.appendChild(card);
        });
    }

    input.addEventListener('change', function () {
        renderPreviews(input.files);
    });

    ['dragenter', 'dragover'].forEach(function (evt) {
        dropzone.addEventListener(evt, function (e) {
            e.preventDefault();
            e.stopPropagation();
            dropzone.classList.add('is-dragover');
        });
    });

    ['dragleave', 'drop'].forEach(function (evt) {
        dropzone.addEventListener(evt, function (e) {
            e.preventDefault();
            e.stopPropagation();
            dropzone.classList.remove('is-dragover');
        });
    });

    dropzone.addEventListener('drop', function (e) {
        var dt = e.dataTransfer;
        if (!dt || !dt.files || dt.files.length === 0) return;
        try {
            input.files = dt.files;
        } catch (_) { }
        renderPreviews(dt.files);
    });

    if (clearBtn) {
        clearBtn.addEventListener('click', function () {
            input.value = '';
            renderPreviews(null);
        });
    }
})();