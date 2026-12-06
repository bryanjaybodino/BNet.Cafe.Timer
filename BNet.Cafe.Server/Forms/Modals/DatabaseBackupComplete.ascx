<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DatabaseBackupComplete.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.DatabaseBackupComplete" %>

<div id="dbBackupCompleteModal" class="bnet-modal-overlay">
    <div class="bnet-modal-container">
        <div class="bnet-modal-header">
            <h3 class="bnet-modal-title">
                <i class="fa-solid fa-circle-check" style="color: var(--primary);"></i> Database Backup Complete
            </h3>
            <span class="bnet-modal-close" onclick="closeDbBackupCompleteModal()">&times;</span>
        </div>
        <div class="bnet-modal-body">
            <div style="display: flex; gap: 12px; align-items: flex-start; margin-bottom: 12px;">
                <div style="background-color: var(--bg-light-tertiary); padding: 10px; border-radius: 8px;">
                    <i class="fa-solid fa-database" style="font-size: 24px; color: var(--primary);"></i>
                </div>
                <div>
                    <div style="font-weight: 600; font-size: 14px;" id="dbBackupModalMessage">All database tables have been exported successfully.</div>
                    <div style="font-size: 12px; color: var(--text-light-secondary); margin-top: 4px;">
                        Tables processed: <span id="dbBackupModalTables" style="font-weight: 600;">0 / 0</span>
                    </div>
                </div>
            </div>

            <div style="background-color: var(--bg-light-tertiary); padding: 8px 12px; border-radius: 6px; font-family: monospace; font-size: 12px; word-break: break-all; color: var(--text-light-secondary);">
                File: <span id="dbBackupModalFileName">-</span>
            </div>
        </div>
        <div class="bnet-modal-footer">
            <span class="btn btn-secondary" onclick="closeDbBackupCompleteModal()">Close</span>
            <a id="dbBackupModalDownloadLink" href="#" download class="btn btn-primary">
                <i class="fa-solid fa-download"></i> Download SQL
            </a>
        </div>
    </div>
</div>

<script type="text/javascript">
    let dbBackupCompleteModalInstance = null;

    function getDbBackupCompleteModal() {
        if (!dbBackupCompleteModalInstance) {
            dbBackupCompleteModalInstance = new BNetModal('#dbBackupCompleteModal');
        }
        return dbBackupCompleteModalInstance;
    }

    function showDbBackupCompleteModal(backupData) {
        var data = backupData || {};
        var fileName = data.fileName || '';
        var idx = parseInt(data.tableIndex || 0, 10);
        var total = parseInt(data.totalTables || 0, 10);

        document.getElementById('dbBackupModalMessage').innerText =
            data.message || 'All database tables have been exported successfully.';
        document.getElementById('dbBackupModalTables').innerText = idx + ' / ' + total;
        document.getElementById('dbBackupModalFileName').innerText = fileName || '-';

        var downloadLink = document.getElementById('dbBackupModalDownloadLink');
        if (downloadLink) {
            if (fileName) {
                downloadLink.href = 'Ashx/DatabaseBackupHandler.ashx?action=download&file=' + encodeURIComponent(fileName);
                downloadLink.style.display = '';
            } else {
                downloadLink.href = '#';
                downloadLink.style.display = 'none';
            }
        }

        getDbBackupCompleteModal().open();
    }

    function closeDbBackupCompleteModal() {
        getDbBackupCompleteModal().close();
    }

    if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
            dbBackupCompleteModalInstance = new BNetModal('#dbBackupCompleteModal');
        });
    }
</script>