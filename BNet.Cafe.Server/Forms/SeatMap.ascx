<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="SeatMap.ascx.cs" Inherits="BNet.Cafe.Server.Forms.SeatMap" %>
<%@ Register Src="~/Forms/Modals/ComputerDelete.ascx" TagPrefix="uc1" TagName="ComputerDelete" %>
<%@ Register Src="~/Forms/Modals/RemoteLogout.ascx" TagPrefix="uc1" TagName="RemoteLogout" %>
<%@ Register Src="~/Forms/Modals/RemoteTimeTransfer.ascx" TagPrefix="uc1" TagName="RemoteTimeTransfer" %>
<%@ Register Src="~/Forms/Modals/RemoteTimePause.ascx" TagPrefix="uc1" TagName="RemoteTimePause" %>
<%@ Register Src="~/Forms/Modals/RemoteShutdown.ascx" TagPrefix="uc1" TagName="RemoteShutdown" %>
<%@ Register Src="~/Forms/Modals/RemoteRestart.ascx" TagPrefix="uc1" TagName="RemoteRestart" %>
<%@ Register Src="~/Forms/Modals/RemoteCleanUp.ascx" TagPrefix="uc1" TagName="RemoteCleanUp" %>
<%@ Register Src="~/Forms/Modals/RemoteWakeUp.ascx" TagPrefix="uc1" TagName="RemoteWakeUp" %>
<%@ Register Src="~/Forms/Modals/RemoteAnnouncements.ascx" TagPrefix="uc1" TagName="RemoteAnnouncements" %>

<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:LinkButton ID="LinkButton_Refresh" runat="server"></asp:LinkButton>
        <!-- Hidden field to send updated coordinates back to Server on save -->
        <asp:HiddenField ID="HiddenField_Positions" runat="server" ClientIDMode="Static" />

        <div class="cards-grid cards-grid-compact" style="display:none">
            <!-- Total Computers Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-desktop"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Total Computers</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Total" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="positive-sm">100% Total</span>
            </div>

            <!-- Offline Computers Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-power-off"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Offline</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Offline" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status gray">Offline</span>
            </div>

            <!-- Occupied Computers Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-user-check"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Occupied</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Occupied" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status red">In Use</span>
            </div>

            <!-- Available Computers Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Available</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Available" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status green">Ready</span>
            </div>
        </div>

        <div class="bnet-table-toolbar">
            <div class="toolbar-filters">
                <div class="search-box">
                    <asp:TextBox ID="TextBox_Search" AutoPostBack="true" runat="server" CssClass="search-input" placeholder="Search computers..." />
                </div>
                <div class="search-box" style="min-width: 160px!important">
                    <asp:DropDownList ID="DropDownList_Status" AutoPostBack="true" runat="server" CssClass="form-control bnet-select">
                        <asp:ListItem Text="All Status" Value="All"></asp:ListItem>
                        <asp:ListItem Text="Occupied" Value="Occupied"></asp:ListItem>
                        <asp:ListItem Text="Available" Value="Available"></asp:ListItem>
                        <asp:ListItem Text="Paused" Value="Paused"></asp:ListItem>
                        <asp:ListItem Text="Offline" Value="Offline"></asp:ListItem>
                        <asp:ListItem Text="Administrator" Value="Administrator"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="search-box" style="min-width: 160px!important">
                    <asp:DropDownList ID="DropDownList_Role" AutoPostBack="true" runat="server" CssClass="form-control bnet-select">
                        <asp:ListItem Text="All Roles" Value="All"></asp:ListItem>
                        <asp:ListItem Text="Guest" Value="GUEST"></asp:ListItem>
                        <asp:ListItem Text="Member" Value="MEMBER"></asp:ListItem>
                        <asp:ListItem Text="VIP" Value="VIP"></asp:ListItem>
                        <asp:ListItem Text="Admin" Value="ADMIN"></asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>

            <div class="toolbar-actions">
                <a class="btn btn-secondary" onclick="openRemoteAnnouncementsModal()">
                    <i class="fa-solid fa-bullhorn"></i>Announcement
                </a>
                <a class="btn btn-secondary" onclick="openPauseModal('')">
                    <i class="fa-solid fa-circle-pause"></i>Pause / Resume Time
                </a>
                <asp:HyperLink ID="HyperLink_Add" NavigateUrl="~/BNetPage.aspx?Form=ComputerCreate" CssClass="btn btn-primary" runat="server">
                    + Add Computer
                </asp:HyperLink>
            </div>
        </div>

        <div class="map-toolbar">
            <div class="map-legend">
                <span class="legend-item"><i class="status-dot green"></i>Available</span>
                <span class="legend-item"><i class="status-dot red"></i>Occupied</span>
                <span class="legend-item"><i class="status-dot yellow"></i>Paused</span>
                <span class="legend-item"><i class="status-dot gray"></i>Offline</span>
            </div>

            <div class="map-controls">
                <!-- Undo / Redo Controls -->
                <div class="history-controls">
                    <button type="button" id="btnUndo" class="action-btn" onclick="undo()" title="Undo (Ctrl+Z)" disabled>
                        <i class="fa-solid fa-rotate-left"></i>
                    </button>
                    <button type="button" id="btnRedo" class="action-btn" onclick="redo()" title="Redo (Ctrl+Y)" disabled>
                        <i class="fa-solid fa-rotate-right"></i>
                    </button>
                </div>

                <!-- Zoom Controls -->
                <div class="zoom-controls">
                    <button type="button" class="action-btn" onclick="adjustZoom(-0.1)"><i class="fa-solid fa-minus"></i></button>
                    <span class="zoom-display" id="zoomText">100%</span>
                    <button type="button" class="action-btn" onclick="adjustZoom(0.1)"><i class="fa-solid fa-plus"></i></button>
                    <button type="button" class="action-btn" onclick="resetZoom()"><i class="fa-solid fa-arrow-rotate-left"></i></button>
                </div>

                <button type="button" id="btnEditMode" class="btn btn-secondary" onclick="toggleEditMode()">
                    <i class="fa-solid fa-arrows-up-down-left-right"></i>Enable Drag & Drop
                </button>

                <asp:LinkButton ID="Button_SaveLayout" runat="server" ClientIDMode="Static"
                    CssClass="btn btn-primary d-none" OnClick="Button_SaveLayout_Click"
                    OnClientClick="prepareLayoutSave();">
                    <i class="fa-solid fa-floppy-disk"></i> Save Layout
                </asp:LinkButton>
            </div>
        </div>

        <!-- Interactive Floor Plan Canvas Wrapper -->
        <div class="floor-plan-container" id="floorPlanContainer">
            <div class="floor-plan-viewport" id="floorPlanViewport">
                <div class="selection-box" id="selectionBox"></div>
                <div class="guide-line v-line" id="guideVLine"></div>
                <div class="guide-line h-line" id="guideHLine"></div>

                <asp:Repeater ID="Repeater_Computers" runat="server">
                    <ItemTemplate>
                        <div class="seat-card <%# Eval("StatusClass") %>"
                            data-id="<%# Eval("DBId") %>"
                            data-name="<%# Eval("DBComputerName") %>"
                            data-role="<%# Eval("CustomerRole") %>"
                            style="left: <%# Eval("PosX") %>px; top: <%# Eval("PosY") %>px;">

                            <div class="seat-top-bar">
                                <span class="seat-status-pill"><%# Eval("Status") %></span>

                                <!-- Custom SeatMap Dropdown -->
                                <div class="seat-custom-dropdown">
                                    <button type="button" class="seat-custom-trigger" onclick="toggleSeatDropdown(event, this)" title="Actions">
                                        <i class="fa-solid fa-ellipsis-vertical"></i>
                                    </button>
                                    <div class="seat-custom-menu">
                                        <asp:Panel ID="Panel_WakeOnLan" Visible='<%# Eval("IsWakeOnLanVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); openWakeUpModal('<%# Eval("DBComputerName") %>', '<%# Eval("DBMACAddress") %>')">
                                                <i class="fa-solid fa-power-off"></i>Wake up PC (WoL)
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_ManageRental" Visible='<%# Eval("IsManageRentalVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); navigateTo('BNetPage.aspx?Form=RentalManage&id=<%# Eval("DBId") %>')">
                                                <i class="fa-regular fa-clock"></i>Manage Rental Session
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Logout" Visible='<%# Eval("IsLogoutVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); openLogoutModal(this, '<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-right-from-bracket"></i>Log Out
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Transfer" Visible='<%# Eval("IsTransferVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); openTransferModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-right-left"></i>Transfer Session
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_PauseResume" Visible='<%# Eval("IsPauseResumeVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); openPauseModal('<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-circle-pause"></i>Pause / Resume Time
                                            </button>
                                        </asp:Panel>
                                        <button type="button" class="seat-custom-item"
                                            onclick="closeAllSeatDropdowns(); navigateTo('BNetPage.aspx?Form=ComputerEarnings&id=<%# Eval("DBId") %>')">
                                            <i class="fa-solid fa-clock-rotate-left"></i>Session History
                                        </button>
                                        <button type="button" class="seat-custom-item"
                                            onclick="closeAllSeatDropdowns(); navigateTo('BNetPage.aspx?Form=ComputerEdit&id=<%# Eval("DBId") %>')">
                                            <i class="fa-solid fa-pen-to-square"></i>Edit Computer
                                        </button>
                                        <asp:Panel ID="Panel_Shutdown" Visible='<%# Eval("IsShutdownVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item danger"
                                                onclick="closeAllSeatDropdowns(); openShutdownModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-power-off"></i>Shutdown
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Restart" Visible='<%# Eval("IsRestartVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item danger"
                                                onclick="closeAllSeatDropdowns(); openRestartModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-rotate-right"></i>Restart
                                            </button>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_CleanUp" Visible='<%# Eval("IsCleanUpVisible") %>' runat="server">
                                            <button type="button" class="seat-custom-item"
                                                onclick="closeAllSeatDropdowns(); openCleanUpModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-broom"></i>Clean Up
                                            </button>
                                        </asp:Panel>
                                        <div class="seat-custom-divider"></div>
                                        <button type="button" class="seat-custom-item danger"
                                            onclick="closeAllSeatDropdowns(); openDeleteModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                            <i class="fa-solid fa-trash-can"></i>Delete Computer
                                        </button>
                                    </div>
                                </div>
                            </div>

                            <div class="seat-header">
                                <div class="seat-icon">
                                    <i class="fa-solid fa-desktop"></i>
                                </div>
                                <div class="seat-title-group">
                                    <span class="seat-name"><%# Eval("DBComputerName") %></span>
                                    <span class="seat-customer <%# Eval("CustomerRoleClass") %>"><%# Eval("CustomerName") %></span>
                                </div>
                            </div>

                            <div class="seat-live-strip">
                                <span class="seat-timer running-timer"
                                    data-start-time='<%# Eval("RawTimeStart") %>'
                                    data-paused='<%# Eval("IsPausedAttr") %>'
                                    data-open-time='<%# Eval("IsOpenTimeAttr") %>'
                                    data-remaining-seconds='<%# Eval("RemainingSecondsAttr") %>'><%# Eval("RunningTime") %></span>
                                <span class="seat-billing"><%# Eval("Billing") %></span>
                            </div>

                            <div class="seat-time-details">
                                <div class="seat-time-row">
                                    <span class="seat-time-label">Start</span>
                                    <span class="seat-time-val" data-raw-start='<%# Eval("RawTimeStart") %>'><%# Eval("TimeStart") %></span>
                                </div>
                                <div class="seat-time-row">
                                    <span class="seat-time-label">End</span>
                                    <span class="seat-time-val" data-raw-end='<%# Eval("RawTimeEnd") %>'><%# Eval("TimeEnd") %></span>
                                </div>
                                <div class="seat-time-row">
                                    <span class="seat-time-label">Total</span>
                                    <span class="seat-time-val"><%# Eval("TotalHours") %></span>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <uc1:ComputerDelete runat="server" ID="ComputerDelete" />
        <uc1:RemoteLogout runat="server" ID="RemoteLogout" />
        <uc1:RemoteTimeTransfer runat="server" ID="RemoteTimeTransfer" />
        <uc1:RemoteTimePause runat="server" ID="RemoteTimePause" />
        <uc1:RemoteShutdown runat="server" ID="RemoteShutdown" />
        <uc1:RemoteRestart runat="server" ID="RemoteRestart" />
        <uc1:RemoteCleanUp runat="server" ID="RemoteCleanUp" />
        <uc1:RemoteWakeUp runat="server" ID="RemoteWakeUp" />
        <uc1:RemoteAnnouncements runat="server" ID="RemoteAnnouncements" />
    </ContentTemplate>
</asp:UpdatePanel>