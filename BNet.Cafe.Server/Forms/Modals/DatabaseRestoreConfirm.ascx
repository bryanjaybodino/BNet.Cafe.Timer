<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DatabaseRestoreConfirm.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.DatabaseRestoreConfirm" %>

<div id="dbRestoreConfirmModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">
                <i class="fa-solid fa-triangle-exclamation" style="color: #ef4444;"></i> Confirm Database Restore
            </h3>
            <span class="bnet-modal-close" onclick="closeDbRestoreConfirmModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <div style="display: flex; gap: 12px; align-items: flex-start; margin-bottom: 12px;">
                <div style="background-color: var(--bg-light-tertiary); padding: 10px; border-radius: 8px;">
                    <i class="fa-solid fa-database" style="font-size: 24px; color: #ef4444;"></i>
                </div>
                <div>
                    <div style="font-weight: 600; font-size: 14px; color: var(--text-light);">
                        This action will wipe all existing tables and data!
                    </div>
                    <div style="font-size: 12px; color: var(--text-light-secondary); margin-top: 4px;">
                        All current records in the active database schema will be deleted and replaced with the contents of the selected SQL backup.
                    </div>
                </div>
            </div>

            <div style="background-color: var(--bg-light-tertiary); padding: 8px 12px; border-radius: 6px; font-family: monospace; font-size: 12px; word-break: break-all; color: var(--text-light-secondary);">
                SQL File: <span id="dbRestoreConfirmFileName">-</span>
            </div>
        </div>
        <div class="bnet-modal-footer">
            <span class="btn btn-secondary" onclick="closeDbRestoreConfirmModal()">Cancel</span>
            <button type="button" class="btn btn-primary" style="background-color: #ef4444; border-color: #ef4444;" onclick="confirmAndExecuteDbRestore()">
                <i class="fa-solid fa-upload"></i> Yes, Restore Now
            </button>
        </div>
    </div>
</div>

<script type="text/javascript">
    let dbRestoreConfirmModalInstance = null;

    function getDbRestoreConfirmModal() {
        if (!dbRestoreConfirmModalInstance) {
            dbRestoreConfirmModalInstance = new BNetModal('#dbRestoreConfirmModal');
        }
        return dbRestoreConfirmModalInstance;
    }

    function showDbRestoreConfirmModal(fileName) {
        document.getElementById('dbRestoreConfirmFileName').innerText = fileName || '-';
        getDbRestoreConfirmModal().open();
    }

    function closeDbRestoreConfirmModal() {
        getDbRestoreConfirmModal().close();
    }

    function confirmAndExecuteDbRestore() {
        closeDbRestoreConfirmModal();
        if (typeof executeDbRestore === 'function') {
            executeDbRestore();
        }
    }

    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            dbRestoreConfirmModalInstance = new BNetModal('#dbRestoreConfirmModal');
        });
    }
</script>