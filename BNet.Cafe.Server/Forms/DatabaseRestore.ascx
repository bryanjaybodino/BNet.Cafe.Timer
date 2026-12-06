<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DatabaseRestore.ascx.cs" Inherits="BNet.Cafe.Server.Forms.DatabaseRestore" %>
<%@ Register Src="~/Forms/Modals/DatabaseRestoreConfirm.ascx" TagPrefix="uc1" TagName="DatabaseRestoreConfirm" %>
<%@ Register Src="~/Forms/Modals/DatabaseRestoreComplete.ascx" TagPrefix="uc1" TagName="DatabaseRestoreComplete" %>

<div class="bnet-table-wrapper">
    <div class="content-header" style="margin-bottom: 24px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px;">
        <div>
            <h1 style="font-size: 20px; display: flex; align-items: center; gap: 8px;">
                <i class="fa-solid fa-rotate-left" style="color: var(--primary);"></i>Database Restore
            </h1>
            <p>Wipe existing database tables and import a .sql backup file with live execution progress</p>
        </div>
        <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
            <input type="file" id="dbRestoreFileInput" accept=".sql" style="display: none;" onchange="onDbRestoreFileSelected(this)" />
            <button type="button" class="btn btn-secondary" id="dbRestoreChooseBtn" onclick="document.getElementById('dbRestoreFileInput').click();">
                <i class="fa-solid fa-folder-open"></i> Choose .SQL File
            </button>
            <button type="button" class="btn btn-primary" id="dbRestoreStartBtn" onclick="startDbRestore()">
                <i class="fa-solid fa-upload"></i> Start Restore
            </button>
        </div>
    </div>

    <!-- Warning Banner -->
    <div class="card" style="padding: 14px 18px; margin-bottom: 20px; border-left: 4px solid #ef4444; background-color: var(--bg-light-tertiary);">
        <div style="font-size: 13px; color: var(--text-light);">
            <i class="fa-solid fa-triangle-exclamation" style="color: #ef4444; margin-right: 6px;"></i>
            <strong>Warning:</strong> Restoring a SQL backup will <strong>delete all existing tables and data</strong> in the active database schema before importing the uploaded file.
        </div>
    </div>

    <!-- Summary Cards -->
    <div class="cards-grid cards-grid-compact" style="margin-bottom: 24px;">
        <div class="card card-compact">
            <div class="card-inline-content">
                <div class="card-icon-sm"><i class="fa-solid fa-gears"></i></div>
                <div class="card-details">
                    <span class="card-title-sm">Current Step</span>
                    <span class="card-value-sm" id="dbRestoreCurrentStep" style="font-family: monospace;">-</span>
                </div>
            </div>
            <span class="bnet-badge-status gray" id="dbRestoreStatusBadge">Idle</span>
        </div>

        <div class="card card-compact">
            <div class="card-inline-content">
                <div class="card-icon-sm"><i class="fa-solid fa-list-check"></i></div>
                <div class="card-details">
                    <span class="card-title-sm">Statements Executed</span>
                    <span class="card-value-sm" id="dbRestoreCounter">0 / 0</span>
                </div>
            </div>
            <span class="positive-sm" id="dbRestorePercentLabel">0%</span>
        </div>

        <div class="card card-compact">
            <div class="card-inline-content">
                <div class="card-icon-sm"><i class="fa-solid fa-file-code"></i></div>
                <div class="card-details">
                    <span class="card-title-sm">SQL File</span>
                    <span class="card-value-sm" id="dbRestoreFileName" style="font-size: 13px; font-family: monospace;">-</span>
                </div>
            </div>
            <span class="bnet-badge-status green">SQL Import</span>
        </div>
    </div>

    <!-- Live Progress Card -->
    <div class="card" style="display: flex; flex-direction: column; gap: 16px; box-shadow: 0 4px 16px rgba(0,0,0,0.04); padding: 24px; margin-bottom: 24px;">
        <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px;">
            <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); margin: 0;">Restore Progress</h3>
            <span id="dbRestorePercentText" style="font-size: 14px; font-weight: 700; color: var(--primary);">0%</span>
        </div>

        <!-- Progress Bar -->
        <div style="width: 100%; height: 14px; border-radius: 999px; background-color: var(--bg-light-tertiary); overflow: hidden;">
            <div id="dbRestoreProgressBar" style="width: 0%; height: 100%; background-color: var(--primary); transition: width 0.25s ease;"></div>
        </div>

        <!-- Live Status Message -->
        <div id="dbRestoreStatusMessage" style="font-size: 13px; color: var(--text-light-secondary); padding: 12px 14px; border-radius: 8px; background-color: var(--bg-light-tertiary);">
            Choose a <strong>.sql</strong> file and click <strong>Start Restore</strong> to wipe existing data and import the backup.
        </div>
    </div>
</div>
<uc1:DatabaseRestoreConfirm runat="server" id="DatabaseRestoreConfirm" />
<uc1:DatabaseRestoreComplete runat="server" id="DatabaseRestoreComplete" />
