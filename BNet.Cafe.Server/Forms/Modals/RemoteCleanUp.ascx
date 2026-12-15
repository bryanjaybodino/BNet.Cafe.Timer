<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="RemoteCleanUp.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.RemoteCleanUp" %>
<asp:HiddenField ID="HiddenField_CleanUpId" runat="server" />
<asp:HiddenField ID="HiddenField_CleanUpClientId" runat="server" />

<!-- BNet Modal Template -->
<div id="cleanUpModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">Confirm Clean Up</h3>
            <span class="bnet-modal-close" onclick="closeCleanUpModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <p>Are you sure you want to clean up computer <strong id="cleanUpTargetName"></strong>?</p>
            <p style="color: var(--text-light-secondary); font-size: 13px; margin-top: 6px;">This action will trigger a remote cleanup routine on the target machine.</p>
        </div>
        <div class="bnet-modal-footer">
            <span class="btn btn-secondary" onclick="closeCleanUpModal()">Cancel</span>
            <asp:LinkButton ID="LinkButton_ConfirmCleanUp" OnClientClick="disableCleanUpButton()" OnClick="LinkButton_ConfirmCleanUp_Click" CssClass="btn btn-danger" runat="server">Clean Up</asp:LinkButton>
        </div>
    </div>
</div>

<script type="text/javascript">
    let cleanUpModalInstance = null;

    function getCleanUpModal() {
        if (!cleanUpModalInstance) {
            cleanUpModalInstance = new BNetModal('#cleanUpModal');
        }
        return cleanUpModalInstance;
    }

    function openCleanUpModal(id, name) {
        document.getElementById('<%= HiddenField_CleanUpId.ClientID %>').value = id;
        document.getElementById('<%= HiddenField_CleanUpClientId.ClientID %>').value = name;
        document.getElementById('cleanUpTargetName').innerText = name;

        getCleanUpModal().open();
    }

    function closeCleanUpModal() {
        getCleanUpModal().close();
    }

    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            cleanUpModalInstance = new BNetModal('#cleanUpModal');
        });
    }

    function disableCleanUpButton() {
        var btn = document.querySelector('[id$="LinkButton_ConfirmCleanUp"]');
        if (btn) {
            btn.classList.add('disabled');
            btn.style.pointerEvents = 'none';
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Processing...';
        }
    }
</script>