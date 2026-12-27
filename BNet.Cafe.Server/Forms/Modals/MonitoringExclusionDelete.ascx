<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="MonitoringExclusionDelete.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.MonitoringExclusionDelete" %>
<asp:HiddenField ID="HiddenField_DeleteId" runat="server" />

<!-- BNet Modal Template -->
<div id="monitoringExclusionDeleteModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">
                <i class="fa-solid fa-trash-can" style="color: var(--danger, #dc3545);"></i> Confirm Delete Exclusion
            </h3>
            <span class="bnet-modal-close" onclick="closeMonitoringExclusionDeleteModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <p>Are you sure you want to delete the monitoring exclusion for <strong id="monitoringExclusionDeleteTargetName"></strong>?</p>
            <p style="color: var(--text-light-secondary); font-size: 13px; margin-top: 6px;">
                This action will remove the word from the monitoring exclusion list.
            </p>
        </div>
        <div class="bnet-modal-footer">
            <span class="btn btn-secondary" onclick="closeMonitoringExclusionDeleteModal()">Cancel</span>
            <asp:LinkButton ID="LinkButton_ConfirmDelete" OnClientClick="disableMonitoringExclusionDeleteButton()" OnClick="LinkButton_ConfirmDelete_Click" CssClass="btn btn-danger" runat="server">
                <i class="fa fa-trash"></i> Delete
            </asp:LinkButton>
        </div>
    </div>
</div>

<script type="text/javascript">
    // Global instance tracker
    let monitoringExclusionDeleteModalInstance = null;

    function getMonitoringExclusionDeleteModal() {
        if (!monitoringExclusionDeleteModalInstance) {
            monitoringExclusionDeleteModalInstance = new BNetModal('#monitoringExclusionDeleteModal');
        }
        return monitoringExclusionDeleteModalInstance;
    }

    function openMonitoringExclusionDeleteModal(id, containWord) {
        document.getElementById('<%= HiddenField_DeleteId.ClientID %>').value = id;
        document.getElementById('monitoringExclusionDeleteTargetName').innerText = containWord;

        getMonitoringExclusionDeleteModal().open();
    }

    function closeMonitoringExclusionDeleteModal() {
        getMonitoringExclusionDeleteModal().close();
    }

    // Re-initialize modal reference on ASP.NET AJAX Partial PostBacks
    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            monitoringExclusionDeleteModalInstance = new BNetModal('#monitoringExclusionDeleteModal');
        });
    }

    function disableMonitoringExclusionDeleteButton() {
        var btn = document.querySelector('[id$="LinkButton_ConfirmDelete"]');
        if (btn) {
            btn.classList.add('disabled');
            btn.style.pointerEvents = 'none';
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Deleting...';
        }
    }
</script>