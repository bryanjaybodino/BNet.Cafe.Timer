<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="DatabaseBackup.ascx.cs" Inherits="BNet.Cafe.Server.Forms.DatabaseBackup" %>
<%@ Register Src="~/Forms/Modals/DatabaseBackupComplete.ascx" TagPrefix="uc1" TagName="DatabaseBackupComplete" %>


<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:LinkButton ID="LinkButton_Refresh" runat="server" OnClick="LinkButton_Refresh_Click" Style="display: none;"></asp:LinkButton>

        <div class="bnet-table-wrapper">
            <div class="content-header" style="margin-bottom: 24px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px;">
                <div>
                    <h1 style="font-size: 20px; display: flex; align-items: center; gap: 8px;">
                        <i class="fa-solid fa-database" style="color: var(--primary);"></i>Database Backup
                    </h1>
                    <p>Export all database tables to a SQL backup file with live table-by-table progress</p>
                </div>
                <div>
                    <button type="button" class="btn btn-primary" id="dbBackupStartBtn" onclick="startDbBackup()">
                        <i class="fa-solid fa-play"></i> Start Backup
                    </button>
                </div>
            </div>

            <!-- Summary Cards -->
            <div class="cards-grid cards-grid-compact" style="margin-bottom: 24px;">
                <div class="card card-compact">
                    <div class="card-inline-content">
                        <div class="card-icon-sm"><i class="fa-solid fa-table"></i></div>
                        <div class="card-details">
                            <span class="card-title-sm">Current Table</span>
                            <span class="card-value-sm" id="dbBackupCurrentTable" style="font-family: monospace;">-</span>
                        </div>
                    </div>
                    <span class="bnet-badge-status gray" id="dbBackupStatusBadge">Idle</span>
                </div>

                <div class="card card-compact">
                    <div class="card-inline-content">
                        <div class="card-icon-sm"><i class="fa-solid fa-list-check"></i></div>
                        <div class="card-details">
                            <span class="card-title-sm">Tables Processed</span>
                            <span class="card-value-sm" id="dbBackupCounter">0 / 0</span>
                        </div>
                    </div>
                    <span class="positive-sm" id="dbBackupPercentLabel">0%</span>
                </div>

                <div class="card card-compact">
                    <div class="card-inline-content">
                        <div class="card-icon-sm"><i class="fa-solid fa-file-code"></i></div>
                        <div class="card-details">
                            <span class="card-title-sm">Output File</span>
                            <span class="card-value-sm" id="dbBackupFileName" style="font-size: 13px; font-family: monospace;">-</span>
                        </div>
                    </div>
                    <span class="bnet-badge-status green">SQL Dump</span>
                </div>
            </div>

            <!-- Live Progress Card -->
            <div class="card" style="display: flex; flex-direction: column; gap: 16px; box-shadow: 0 4px 16px rgba(0,0,0,0.04); padding: 24px; margin-bottom: 24px;">
                <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px;">
                    <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); margin: 0;">Backup Progress</h3>
                    <span id="dbBackupPercentText" style="font-size: 14px; font-weight: 700; color: var(--primary);">0%</span>
                </div>

                <!-- Progress Bar -->
                <div style="width: 100%; height: 14px; border-radius: 999px; background-color: var(--bg-light-tertiary); overflow: hidden;">
                    <div id="dbBackupProgressBar" style="width: 0%; height: 100%; background-color: var(--primary); transition: width 0.25s ease;"></div>
                </div>

                <!-- Live Status Message -->
                <div id="dbBackupStatusMessage" style="font-size: 13px; color: var(--text-light-secondary); padding: 12px 14px; border-radius: 8px; background-color: var(--bg-light-tertiary);">
                    Click <strong>Start Backup</strong> to begin exporting database tables.
                </div>
            </div>

            <!-- SQL Backup Files Table -->
            <div class="bnet-table-container">
                <asp:GridView ID="GridViewTable" runat="server" ShowHeaderWhenEmpty="true"
                    AutoGenerateColumns="False" CssClass="bnet-table" GridLines="None"
                    AllowPaging="True" OnPageIndexChanging="GridViewTable_PageIndexChanging">

                    <PagerSettings Mode="NumericFirstLast" FirstPageText="&laquo;" LastPageText="&raquo;" PreviousPageText="&lsaquo;" NextPageText="&rsaquo;" PageButtonCount="5" />
                    <PagerStyle CssClass="bnet-pagination" HorizontalAlign="Center" />

                    <Columns>
                        <asp:TemplateField HeaderText="Action" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <a class="btn btn-sm btn-primary"
                                   href='<%# "Ashx/DatabaseBackupHandler.ashx?action=download&file=" + Server.UrlEncode(Convert.ToString(Eval("FileName"))) %>'
                                   download>
                                    <i class="fa-solid fa-download"></i> Download
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="File Name" ItemStyle-Width="320px">
                            <ItemTemplate>
                                <asp:Label ID="Label_FileName" runat="server" Text='<%# Eval("FileName") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="File Size" ItemStyle-Width="140px">
                            <ItemTemplate>
                                <asp:Label ID="Label_FileSize" runat="server" Text='<%# Eval("FileSizeFormatted") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Date Created" ItemStyle-Width="220px">
                            <ItemTemplate>
                                <asp:Label ID="Label_CreatedAt" runat="server" Text='<%# Eval("CreatedAtFormatted") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
            <asp:Panel ID="Panel_Pagination" runat="server" />
        </div>
    </ContentTemplate>
</asp:UpdatePanel>
<uc1:DatabaseBackupComplete runat="server" id="DatabaseBackupComplete" />
