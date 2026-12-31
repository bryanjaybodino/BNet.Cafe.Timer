<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="RemoteClientPatcher.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.RemoteClientPatcher" %>
<asp:HiddenField ID="HiddenField_PatchId" runat="server" />
<asp:HiddenField ID="HiddenField_PatchClientId" runat="server" />

<!-- BNet Modal Template -->
<div id="patchClientModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">Confirm Patch Client</h3>
            <span class="bnet-modal-close" onclick="closePatchClientModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <p>Are you sure you want to patch client on computer <strong id="patchTargetName"></strong>?</p>
            <p style="color: var(--text-light-secondary); font-size: 13px; margin-top: 6px;">This action will push the client patch to the target machine.</p>
        </div>
        <div class="bnet-modal-footer">
            <span class="btn btn-secondary" onclick="closePatchClientModal()">Cancel</span>
            <asp:LinkButton ID="LinkButton_ConfirmPatch" OnClientClick="disablePatchButton()" OnClick="LinkButton_ConfirmPatch_Click" CssClass="btn btn-primary" runat="server">Patch Client</asp:LinkButton>
        </div>
    </div>
</div>

<script type="text/javascript">
    let patchClientModalInstance = null;

    function getPatchClientModal() {
        if (!patchClientModalInstance) {
            patchClientModalInstance = new BNetModal('#patchClientModal');
        }
        return patchClientModalInstance;
    }

    function openPatchClientModal(id, name) {
        document.getElementById('<%= HiddenField_PatchId.ClientID %>').value = id;
        document.getElementById('<%= HiddenField_PatchClientId.ClientID %>').value = name;
        document.getElementById('patchTargetName').innerText = name;

        getPatchClientModal().open();
    }

    function closePatchClientModal() {
        getPatchClientModal().close();
    }

    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            patchClientModalInstance = new BNetModal('#patchClientModal');
        });
    }

    function disablePatchButton() {
        var btn = document.querySelector('[id$="LinkButton_ConfirmPatch"]');
        if (btn) {
            btn.classList.add('disabled');
            btn.style.pointerEvents = 'none';
            btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Processing...';
        }
    }
</script>