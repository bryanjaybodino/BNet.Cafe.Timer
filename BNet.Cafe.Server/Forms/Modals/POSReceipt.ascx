<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="POSReceipt.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.POSReceipt" %>

<div id="posReceiptModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container" style="max-width: 420px;">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">
                <i class="fa-solid fa-circle-check" style="color: #22c55e;"></i>Transaction Successful
            </h3>
        </div>

        <div class="bnet-modal-body" style="display: flex; flex-direction: column; gap: 14px;">
            <!-- Amount Display -->
            <div style="background-color: var(--bg-light-tertiary); padding: 12px; border-radius: 8px; text-align: center;">
                <span style="font-size: 12px; color: var(--text-light-secondary); display: block; margin-bottom: 2px;">Total Amount Due</span>
                <span style="font-size: 26px; font-weight: bold; color: #22c55e;">₱<span id="receiptTotalAmount">0.00</span></span>
            </div>

            <!-- Customer Cash Input -->
            <div>
                <label style="font-size: 13px; font-weight: 600; display: block; margin-bottom: 6px;">Customer Cash (₱)</label>
                <input type="number" id="inputCustomerCash" class="search-input" placeholder="0.00" min="0" step="any" oninput="handleQuantityInput(this);" style="width: 100%; font-size: 16px; font-weight: 600; text-align: right;" />
            </div>

            <!-- Calculated Change Display -->
            <div style="display: flex; justify-content: space-between; align-items: center; background: var(--bg-light-tertiary); padding: 10px 14px; border-radius: 6px;">
                <span style="font-weight: 600; font-size: 14px;">Change:</span>
                <span style="font-size: 18px; font-weight: 700; color: var(--primary);" id="receiptChangeDisplay">₱0.00</span>
            </div>

            <!-- Warning for Insufficient Cash -->
            <div id="cashWarning" style="color: #ef4444; font-size: 12px; display: none; text-align: center;">
                Customer cash is less than the total amount due.
            </div>
        </div>

        <div class="bnet-modal-footer" style="display: flex; gap: 10px;">
            <asp:HiddenField ID="HiddenField_CashPaid" runat="server" ClientIDMode="Static" />
            <asp:LinkButton ID="LinkButton_PrintReceipt" runat="server"
                CssClass="btn btn-secondary"
                OnClientClick="return preparePOSReceiptPrint();"
                OnClick="LinkButton_PrintReceipt_Click"
                Style="flex: 1; justify-content: center;">
                <i class="fa-solid fa-print"></i> Print Receipt
            </asp:LinkButton>
            <button type="button" class="btn btn-primary" id="btnDoneReceipt" onclick="closePOSReceiptModal()" style="flex: 1; justify-content: center;" disabled>
                Done
            </button>
        </div>
    </div>
</div>

<script type="text/javascript">
    let posReceiptModalInstance = null;
    let currentReceiptTotal = 0;

    function formatReceiptAmount(amount) {
        const numericAmount = parseFloat(amount) || 0;
        return Number(numericAmount.toFixed(2)).toLocaleString('en-US', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    function getPOSReceiptModal() {
        if (!posReceiptModalInstance) {
            posReceiptModalInstance = new BNetModal('#posReceiptModal');
        }
        return posReceiptModalInstance;
    }

    function openPOSReceiptModal(total) {
        currentReceiptTotal = Number((parseFloat(total) || 0).toFixed(2));

        // Reset inputs and displays
        document.getElementById('receiptTotalAmount').innerText = formatReceiptAmount(currentReceiptTotal);
        const cashInput = document.getElementById('inputCustomerCash');
        cashInput.value = currentReceiptTotal <= 0 ? '0.00' : '';
        const hiddenCash = document.getElementById('HiddenField_CashPaid');
        if (hiddenCash) hiddenCash.value = '0.00';
        document.getElementById('receiptChangeDisplay').innerText = '₱0.00';
        document.getElementById('cashWarning').style.display = 'none';
        document.getElementById('btnDoneReceipt').disabled = currentReceiptTotal > 0;
        if (currentReceiptTotal <= 0) {
            calculatePOSReceiptChange();
        }

        // Open Modal using BNetModal instance
        getPOSReceiptModal().open();

        // Prevent closing when user clicks outside the modal on the backdrop overlay
        const overlay = document.getElementById('posReceiptModal');
        if (overlay) {
            // Remove previous event listener to prevent duplication
            overlay.removeEventListener('click', preventBackdropClose, true);
            // Add event listener on CAPTURE phase to intercept click before BNetModal handles it
            overlay.addEventListener('click', preventBackdropClose, true);
        }

        setTimeout(function () {
            if (cashInput) cashInput.focus();
        }, 100);
    }

    function preventBackdropClose(e) {
        const overlay = document.getElementById('posReceiptModal');
        // If the user clicked directly on the outer backdrop/overlay (outside container)
        if (e.target === overlay) {
            e.stopPropagation();
            e.stopImmediatePropagation();
            e.preventDefault();
        }
    }

    function preparePOSReceiptPrint() {
        const cashInput = document.getElementById('inputCustomerCash');
        const warning = document.getElementById('cashWarning');
        const rawValue = cashInput ? cashInput.value.trim() : '';
        const cashPaid = rawValue !== '' ? Number((parseFloat(rawValue) || 0).toFixed(2)) : 0;

        if (currentReceiptTotal > 0 && (rawValue === '' || isNaN(cashPaid) || cashPaid < currentReceiptTotal)) {
            if (warning) {
                warning.innerText = rawValue === ''
                    ? 'Please enter customer cash before printing the receipt.'
                    : 'Customer cash is less than the total amount due.';
                warning.style.display = 'block';
            }
            if (cashInput) cashInput.focus();
            return false;
        }

        if (isNaN(cashPaid) || cashPaid < currentReceiptTotal) {
            if (warning) {
                warning.innerText = 'Customer cash is less than the total amount due.';
                warning.style.display = 'block';
            }
            if (cashInput) cashInput.focus();
            return false;
        }

        if (warning) {
            warning.innerText = 'Customer cash is less than the total amount due.';
            warning.style.display = 'none';
        }

        const hiddenCash = document.getElementById('HiddenField_CashPaid');
        if (hiddenCash) {
            hiddenCash.value = cashPaid.toFixed(2);
        }
        return true;
    }

    function calculatePOSReceiptChange() {
        const cashInput = document.getElementById('inputCustomerCash');
        const rawValue = cashInput ? cashInput.value.trim() : '';
        const cashPaid = rawValue !== '' ? Number((parseFloat(rawValue) || 0).toFixed(2)) : (currentReceiptTotal <= 0 ? 0 : NaN);
        const change = Number((cashPaid - currentReceiptTotal).toFixed(2));

        const changeDisplay = document.getElementById('receiptChangeDisplay');
        const warning = document.getElementById('cashWarning');
        const doneBtn = document.getElementById('btnDoneReceipt');

        if (!isNaN(cashPaid) && cashPaid >= currentReceiptTotal && currentReceiptTotal >= 0) {
            changeDisplay.innerText = '₱' + formatReceiptAmount(change);
            changeDisplay.style.color = '#16a34a';
            warning.innerText = 'Customer cash is less than the total amount due.';
            warning.style.display = 'none';
            doneBtn.disabled = false;
        } else {
            changeDisplay.innerText = '₱0.00';
            changeDisplay.style.color = '#ef4444';
            warning.innerText = 'Customer cash is less than the total amount due.';
            warning.style.display = (!isNaN(cashPaid) && cashPaid > 0 && cashPaid < currentReceiptTotal) ? 'block' : 'none';
            doneBtn.disabled = true;
        }
    }

    function closePOSReceiptModal() {
        getPOSReceiptModal().close();
        ShowAlert('Transaction completed', 'success');
    }

    // Re-initialize modal reference on ASP.NET AJAX Partial PostBacks
    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            posReceiptModalInstance = new BNetModal('#posReceiptModal');
        });
    }
</script>