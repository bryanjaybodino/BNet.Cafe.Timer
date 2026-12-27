<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Computers.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Computers" %>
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

        <div class="cards-grid cards-grid-compact">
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

        <style>
            .bnet-income-strip {
                display: grid;
                grid-template-columns: 1.25fr repeat(4, minmax(0, 1fr));
                gap: 10px;
                margin-bottom: 12px;
            }

            .bnet-income-item {
                display: flex;
                align-items: center;
                justify-content: space-between;
                gap: 10px;
                padding: 10px 14px;
                border-radius: 10px;
                background-color: var(--bg-light-secondary);
                border: 1px solid var(--border-light);
                color: var(--text-light);
                box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
            }

            .bnet-income-item.total {
                background-color: rgba(16, 185, 129, 0.14);
                border-color: rgba(16, 185, 129, 0.35);
                color: #059669;
            }

            [data-theme="dark"] .bnet-income-item.total {
                background-color: rgba(16, 185, 129, 0.18);
                border-color: rgba(52, 211, 153, 0.38);
                color: #34d399;
            }

            .bnet-income-meta {
                display: flex;
                flex-direction: column;
                gap: 2px;
                min-width: 0;
            }

            .bnet-income-label {
                font-size: 0.72rem;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 0.04em;
                color: var(--text-light-secondary);
                white-space: nowrap;
            }

            .bnet-income-item.total .bnet-income-label {
                color: #059669;
            }

            [data-theme="dark"] .bnet-income-item.total .bnet-income-label {
                color: #34d399;
            }

            .bnet-income-val {
                font-size: 1.05rem;
                font-weight: 800;
                line-height: 1.15;
                color: var(--text-light);
                font-variant-numeric: tabular-nums;
                white-space: nowrap;
            }

            .bnet-income-item.total .bnet-income-val {
                font-size: 1.2rem;
                color: #047857;
            }

            [data-theme="dark"] .bnet-income-item.total .bnet-income-val {
                color: #6ee7b7;
            }

            .bnet-income-icon {
                font-size: 0.95rem;
                color: var(--text-light-secondary);
                flex-shrink: 0;
            }

            .bnet-income-badge {
                font-size: 0.68rem;
                font-weight: 700;
                text-transform: uppercase;
                letter-spacing: 0.04em;
                padding: 3px 8px;
                border-radius: 999px;
                color: #059669;
                background-color: rgba(16, 185, 129, 0.16);
                border: 1px solid rgba(16, 185, 129, 0.35);
                white-space: nowrap;
                flex-shrink: 0;
            }

            [data-theme="dark"] .bnet-income-badge {
                color: #34d399;
                background-color: rgba(16, 185, 129, 0.22);
                border-color: rgba(52, 211, 153, 0.4);
            }

            @media (max-width: 1100px) {
                .bnet-income-strip {
                    grid-template-columns: repeat(2, minmax(0, 1fr));
                }

                .bnet-income-item.total {
                    grid-column: 1 / -1;
                }
            }

            @media (max-width: 640px) {
                .bnet-income-strip {
                    grid-template-columns: repeat(2, minmax(0, 1fr));
                    gap: 8px;
                }

                .bnet-income-item.total {
                    grid-column: 1 / -1;
                }

                .bnet-income-item {
                    padding: 9px 11px;
                }

                .bnet-income-val {
                    font-size: 0.98rem;
                }
            }
        </style>

        <div class="bnet-income-strip" aria-label="Income Summary">
            <div class="bnet-income-item total">
                <div class="bnet-income-meta">
                    <span class="bnet-income-label">Total Income</span>
                    <span class="bnet-income-val">
                        <asp:Label ID="Label_TotalIncome" runat="server" Text="₱0.00"></asp:Label>
                    </span>
                </div>
                <span class="bnet-income-badge">Total</span>
            </div>

            <div class="bnet-income-item">
                <div class="bnet-income-meta">
                    <span class="bnet-income-label">Total Rental</span>
                    <span class="bnet-income-val">
                        <asp:Label ID="Label_TotalRental" runat="server" Text="₱0.00"></asp:Label>
                    </span>
                </div>
                <i class="fa-solid fa-desktop bnet-income-icon"></i>
            </div>

            <div class="bnet-income-item">
                <div class="bnet-income-meta">
                    <span class="bnet-income-label">Top Up</span>
                    <span class="bnet-income-val">
                        <asp:Label ID="Label_TopUp" runat="server" Text="₱0.00"></asp:Label>
                    </span>
                </div>
                <i class="fa-solid fa-wallet bnet-income-icon"></i>
            </div>

            <div class="bnet-income-item">
                <div class="bnet-income-meta">
                    <span class="bnet-income-label">Sales Revenue</span>
                    <span class="bnet-income-val">
                        <asp:Label ID="Label_SalesRevenue" runat="server" Text="₱0.00"></asp:Label>
                    </span>
                </div>
                <i class="fa-solid fa-cart-shopping bnet-income-icon"></i>
            </div>

            <div class="bnet-income-item">
                <div class="bnet-income-meta">
                    <span class="bnet-income-label">Voucher Income</span>
                    <span class="bnet-income-val">
                        <asp:Label ID="Label_VoucherIncome" runat="server" Text="₱0.00"></asp:Label>
                    </span>
                </div>
                <i class="fa-solid fa-ticket bnet-income-icon"></i>
            </div>
        </div>

        <div class="bnet-table-wrapper">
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

            <div class="bnet-table-container">
                <asp:GridView ID="GridViewTable" runat="server" ShowHeaderWhenEmpty="true"
                    AutoGenerateColumns="False" CssClass="bnet-table" GridLines="None"
                    AllowPaging="True" OnPageIndexChanging="GridViewTable_PageIndexChanging">

                    <PagerSettings Mode="NumericFirstLast" FirstPageText="&laquo;" LastPageText="&raquo;" PreviousPageText="&lsaquo;" NextPageText="&rsaquo;" PageButtonCount="5" />
                    <PagerStyle CssClass="bnet-pagination" HorizontalAlign="Center" />

                    <Columns>
                        <asp:TemplateField HeaderText="Action" ItemStyle-Width="120px">
                            <ItemTemplate>
                                <div class="bnet-dropdown" tabindex="0">
                                    <button type="button" class="bnet-dropdown-toggle">
                                        Command <i class="fa-solid fa-chevron-down"></i>
                                    </button>
                                    <div class="bnet-dropdown-menu">
                                        <!-- Wake on LAN (Visible only when offline & MAC exists) -->
                                        <asp:Panel ID="Panel_WakeOnLan" Visible='<%# Eval("IsWakeOnLanVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item"
                                                onclick="openWakeUpModal('<%# Eval("DBComputerName") %>', '<%# Eval("DBMACAddress") %>')">
                                                <i class="fa-solid fa-power-off" style="color: var(--primary);"></i>Wake up PC (WoL)
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_ManageRental" Visible='<%# Eval("IsManageRentalVisible") %>' runat="server">
                                            <a onclick="navigateTo('BNetPage.aspx?Form=RentalManage&id=<%# Eval("DBId") %>')" class="bnet-dropdown-item">
                                                <i class="fa-regular fa-clock"></i>Manage Rental Session
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Logout" Visible='<%# Eval("IsLogoutVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item"
                                                onclick="openLogoutModal(this, '<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-right-from-bracket"></i>Log Out
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Transfer" Visible='<%# Eval("IsTransferVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item"
                                                onclick="openTransferModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-right-left"></i>Transfer Session
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_PauseResume" Visible='<%# Eval("IsPauseResumeVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item" onclick="openPauseModal('<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-circle-pause"></i>Pause / Resume Time
                                            </a>
                                        </asp:Panel>
                                        <a onclick="navigateTo('BNetPage.aspx?Form=ComputerEarnings&id=<%# Eval("DBId") %>')" class="bnet-dropdown-item">
                                            <i class="fa-solid fa-clock-rotate-left"></i>Session History
                                        </a>
                                        <a onclick="navigateTo('BNetPage.aspx?Form=ComputerEdit&id=<%# Eval("DBId") %>')" class="bnet-dropdown-item">
                                            <i class="fa-solid fa-pen-to-square"></i>Edit Computer
                                        </a>
                                        <asp:Panel ID="Panel_Shutdown" Visible='<%# Eval("IsShutdownVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item text-danger"
                                                onclick="openShutdownModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-power-off"></i>Shutdown
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_Restart" Visible='<%# Eval("IsRestartVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item text-danger"
                                                onclick="openRestartModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-rotate-right"></i>Restart
                                            </a>
                                        </asp:Panel>
                                        <asp:Panel ID="Panel_CleanUp" Visible='<%# Eval("IsCleanUpVisible") %>' runat="server">
                                            <a class="bnet-dropdown-item"
                                                onclick="openCleanUpModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                                <i class="fa-solid fa-broom"></i>Clean Up
                                            </a>
                                        </asp:Panel>
                                        <div class="bnet-dropdown-divider"></div>
                                        <span class="bnet-dropdown-item text-danger" onclick="openDeleteModal('<%# Eval("DBId") %>', '<%# Eval("DBComputerName") %>')">
                                            <i class="fa-solid fa-trash-can"></i>Delete Computer
                                        </span>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Computer Name" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBId" Visible="false" runat="server" Text='<%# Eval("DBId") %>'></asp:Label>
                                <asp:Label ID="Label_DBComputerName" runat="server" Text='<%# Eval("DBComputerName") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="IP Address" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_IPAddress" runat="server" Text='<%# Eval("IPAddress") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Customer Name" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_CustomerName" runat="server" Text='<%# Eval("CustomerName") %>' Style='<%# "color: " + Eval("CustomerNameColor") + "; font-weight: 600;" %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Time Start" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_TimeStart" runat="server" Text='<%# Eval("TimeStart") %>' data-raw-start='<%# Eval("RawTimeStart") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Time End" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_TimeEnd" runat="server" Text='<%# Eval("TimeEnd") %>' data-raw-end='<%# Eval("RawTimeEnd") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Total Hours" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_TotalHours" runat="server" Text='<%# Eval("TotalHours") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Time" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <span class="running-timer"
                                    data-start-time='<%# Eval("RawTimeStart") %>'
                                    data-paused='<%# Eval("IsPausedAttr") %>'
                                    data-open-time='<%# Eval("IsOpenTimeAttr") %>'
                                    data-remaining-seconds='<%# Eval("RemainingSecondsAttr") %>'>
                                    <%# Eval("RunningTime") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Status" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Status" runat="server" Text='<%# Eval("Status") %>' CssClass='<%# Eval("StatusCssClass") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Billing" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Billing" runat="server" Text='<%# Eval("Billing") %>' data-role='<%# Eval("CustomerRole") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Version Status" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_VersionStatus" runat="server" Text='<%# Eval("DBVersionStatus") %>' CssClass='<%# Eval("VersionStatusCssClass") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
            <asp:Panel ID="Panel_Pagination" runat="server" />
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