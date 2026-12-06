<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DatabaseRestoreComplete.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.DatabaseRestoreComplete" %>

<div id="dbRestoreCompleteModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">
                <i class="fa-solid fa-circle-check" style="color: var(--primary);"></i> Database Restore Complete
            </h3>
            <span class="bnet-modal-close" onclick="closeDbRestoreCompleteModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <div style="display: flex; gap: 12px; align-items: flex-start; margin-bottom: 12px;">
                <div style="background-color: var(--bg-light-tertiary); padding: 10px; border-radius: 8px;">
                    <i class="fa-solid fa-rotate-left" style="font-size: 24px; color: var(--primary);"></i>
                </div>
                <div>
                    <div style="font-weight: 600; font-size: 14px;" id="dbRestoreModalMessage">Database restore completed successfully.</div>
                    <div style="font-size: 12px; color: var(--text-light-secondary); margin-top: 4px;">
                        Statements executed: <span id="dbRestoreModalStatements" style="font-weight: 600;">0 / 0</span>
                    </div>
                </div>
            </div>

            <div style="background-color: var(--bg-light-tertiary); padding: 8px 12px; border-radius: 6px; font-family: monospace; font-size: 12px; word-break: break-all; color: var(--text-light-secondary);">
                SQL File: <span id="dbRestoreModalFileName">-</span>
            </div>
        </div>
        <div class="bnet-modal-footer">
            <button type="button" class="btn btn-primary" onclick="closeDbRestoreCompleteModal()">Done</button>
        </div>
    </div>
</div>

<script type="text/javascript">
    let dbRestoreCompleteModalInstance = null;

    function getDbRestoreCompleteModal() {
        if (!dbRestoreCompleteModalInstance) {
            dbRestoreCompleteModalInstance = new BNetModal('#dbRestoreCompleteModal');
        }
        return dbRestoreCompleteModalInstance;
    }

    function showDbRestoreCompleteModal(restoreData) {
        var data = restoreData || {};
        var idx = parseInt(data.statementIndex || 0, 10);
        var total = parseInt(data.totalStatements || 0, 10);
        var fileName = data.fileName || document.getElementById('dbRestoreFileName').innerText || '-';

        document.getElementById('dbRestoreModalMessage').innerText =
            data.message || 'Database restore completed successfully.';
        document.getElementById('dbRestoreModalStatements').innerText = idx + ' / ' + total;
        document.getElementById('dbRestoreModalFileName').innerText = fileName;

        getDbRestoreCompleteModal().open();
    }

    function closeDbRestoreCompleteModal() {
        getDbRestoreCompleteModal().close();
    }

    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            dbRestoreCompleteModalInstance = new BNetModal('#dbRestoreCompleteModal');
        });
    }
</script>