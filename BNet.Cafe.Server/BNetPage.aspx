<%@ Page Language="C#" AutoEventWireup="true" Async="true" EnableEventValidation="false" AsyncTimeout="1000000000" CodeBehind="BNetPage.aspx.cs" Inherits="BNet.Cafe.Server.BNetPage" %>

<%@ Register Src="~/Forms/Modals/GitHubUpdateModal.ascx" TagPrefix="uc1" TagName="GitHubUpdateModal" %>
<%@ Register Src="~/Forms/Modals/ChatMessage.ascx" TagPrefix="uc1" TagName="ChatMessage" %>



<!DOCTYPE html>
<html lang="en">
<head>
    <script>
        (function () {
            var savedTheme = localStorage.getItem('theme') || 'light';
            document.documentElement.setAttribute('data-theme', savedTheme);
            document.documentElement.classList.add('no-transitions');
        })();
    </script>
    <meta charset="UTF-8" />
    <meta name='viewport' content='width=device-width, initial-scale=1.0, minimum-scale=1.0, maximum-scale=1.0, user-scalable=no' />
    <meta http-equiv="X-UA-Compatible" content="IE=edge,chrome=1" />
    <meta name="google" content="notranslate" />
    <meta name="robots" content="noarchive, noindex, nosnippet" />
    <link rel="icon" type="image/png" href="App/icon.png">
    <title>BNet Cafe</title>
    <link href="Assets/fontawesome/font-awesome.min.css" rel="stylesheet" />
    <% Response.Write(BNet.Cafe.Server.Services.FileCssHelper.StyleSheetVersion("Assets/bundle.min.css")); %>
</head>
<body oncontextmenu="return false;">
    <div id="pageLoadingOverlay" class="loading-overlay">
        <div class="loading-spinner"></div>
    </div>
    <div class="container">
        <!-- Include GitHub Update Modal -->
        <uc1:GitHubUpdateModal runat="server" ID="GitHubUpdateModal" />
        <!-- Sidebar -->
        <div class="sidebar" id="sidebar">
            <div class="logo">
                <i class="fas fa-cube"></i>
                <span runat="server" id="ComshopName">BNet Cafe</span>
                <asp:Label ID="lblServerIp" runat="server" Text="" />
            </div>

            <div class="sidebar-menu">
                <!-- GENERAL / DASHBOARD -->
                <div class="menu-item">
                    <asp:HyperLink ID="HyperLink_Dashboard" runat="server" ToolTip="Dashboard" onclick="navigateTo('?Form=Dashboard'); return false;">
                        <i class="fas fa-home"></i><span>Dashboard</span>
                    </asp:HyperLink>
                </div>

                <!-- SECTION: COMPUTER RENTAL -->
                <details class="menu-group" id="group_Computers" runat="server">
                    <summary class="menu-header" title="Computer Rental">
                        <i class="fas fa-desktop"></i>
                        <span>Computer Rental</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_Computers" runat="server" ToolTip="Computers" onclick="navigateTo('?Form=Computers'); return false;">
                            <i class="fas fa-computer"></i><span>Computers</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_VoucherManage" runat="server" ToolTip="VoucherManage" onclick="navigateTo('?Form=VoucherManage'); return false;">
                            <i class="fa-solid fa-ticket"></i><span>Add Voucher</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_SeatMap" runat="server" ToolTip="SeatMap" onclick="navigateTo('?Form=SeatMap'); return false;">
                            <i class="fas fa-map-location-dot"></i><span>Seat Map</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Remote" runat="server" ToolTip="Remote" onclick="navigateTo('?Form=Remote'); return false;">
                            <i class="fas fa-display"></i><span>Remote</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Performance" runat="server" ToolTip="Performance" onclick="navigateTo('?Form=Performance'); return false;">
                            <i class="fas fa-gauge-high"></i><span>Performance</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_GameMonitoring" runat="server" ToolTip="GameMonitoring" onclick="navigateTo('?Form=GameMonitoring'); return false;">
                            <i class="fas fa-gamepad"></i><span>Game Monitoring</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: BILLING & POINTS -->
                <details class="menu-group" id="group_Billing" runat="server">
                    <summary class="menu-header" title="Billing & Points">
                        <i class="fas fa-wallet"></i>
                        <span>Billing & Points</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_Rentals" runat="server" ToolTip="Rental" onclick="navigateTo('?Form=Rentals'); return false;">
                            <i class="fa-solid fa-file-invoice-dollar"></i><span>Billings</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Vouchers" runat="server" ToolTip="Vouchers" onclick="navigateTo('?Form=Vouchers'); return false;">
                            <i class="fa-solid fa-ticket"></i><span>Vouchers</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_TopUp" runat="server" ToolTip="TopUp" onclick="navigateTo('?Form=TopUp'); return false;">
                            <i class="fas fa-trophy"></i><span>Top-Up</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_TopUpUsers" runat="server" ToolTip="TopUpUsers" onclick="navigateTo('?Form=TopUpUsers'); return false;">
                            <i class="fas fa-crown"></i><span>Top-Up Users</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Points" runat="server" ToolTip="Points" onclick="navigateTo('?Form=Points'); return false;">
                            <i class="fas fa-star"></i><span>Points</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Collections" runat="server" ToolTip="Collections" onclick="navigateTo('?Form=Collections'); return false;">
                            <i class="fas fa-file-invoice"></i><span>Collections</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Logs" runat="server" ToolTip="Logs" onclick="navigateTo('?Form=Logs'); return false;">
                            <i class="fa-solid fa-list-check"></i><span>Logs</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: POS & INVENTORY -->
                <details class="menu-group" id="group_POS" runat="server">
                    <summary class="menu-header" title="POS & Inventory">
                        <i class="fas fa-boxes-packing"></i>
                        <span>POS & Inventory</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_POS" runat="server" ToolTip="POS" onclick="navigateTo('?Form=POS'); return false;">
                            <i class="fas fa-cart-shopping"></i><span>Point of Sale</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Sales" runat="server" ToolTip="Sales" NavigateUrl="?Form=Sales" onclick="navigateTo('?Form=Sales'); return false;">
                            <i class="fas fa-chart-line"></i><span>Sales</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Inventory" runat="server" ToolTip="Inventory" onclick="navigateTo('?Form=Inventory'); return false;">
                            <i class="fas fa-boxes-stacked"></i><span>Inventory</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_StockIn" runat="server" ToolTip="StockIn" onclick="navigateTo('?Form=StockIn'); return false;">
                            <i class="fas fa-boxes-packing"></i><span>Stock In</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Suppliers" runat="server" ToolTip="Suppliers" onclick="navigateTo('?Form=Suppliers'); return false;">
                            <i class="fas fa-truck-field"></i><span>Suppliers</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: SPORT TIMER -->
                <details class="menu-group d-none" id="group_SportTimer" runat="server">
                    <summary class="menu-header" title="Sport Timer">
                        <i class="fas fa-stopwatch"></i>
                        <span>Sport Timer</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_SportTimer" runat="server" ToolTip="SportTimer" onclick="navigateTo('?Form=SportTimer'); return false;">
                            <i class="fas fa-stopwatch-20"></i><span>Sport Timer</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: KIOSK & APPS -->
                <details class="menu-group" id="group_Kiosk" runat="server">
                    <summary class="menu-header" title="Kiosk & Apps">
                        <i class="fas fa-tv"></i>
                        <span>Kiosk & Apps</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_KioskMode" runat="server" ToolTip="KioskMode" onclick="navigateTo('?Form=KioskMode'); return false;">
                            <i class="fas fa-expand"></i><span>Kiosk Mode</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_KioskLogs" runat="server" ToolTip="KioskLogs" onclick="navigateTo('?Form=KioskLogs'); return false;">
                            <i class="fas fa-note-sticky"></i><span>Kiosk Logs</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_DownloadApp" runat="server" ToolTip="DownloadApp" onclick="navigateTo('?Form=DownloadApp'); return false;">
                            <i class="fas fa-download"></i><span>Download App</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: MANAGEMENT -->
                <details class="menu-group" id="group_Management" runat="server">
                    <summary class="menu-header" title="Management">
                        <i class="fas fa-sliders"></i>
                        <span>Management</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_Users" runat="server" ToolTip="User" onclick="navigateTo('?Form=Users'); return false;">
                            <i class="fas fa-users"></i><span>Users</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_SpinWheel" runat="server" ToolTip="SpinWheel" onclick="navigateTo('?Form=SpinWheel'); return false;">
                            <i class="fa-solid fa-dharmachakra"></i><span>Spin Wheel</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Maintenance" runat="server" ToolTip="Maintenance" onclick="navigateTo('?Form=Maintenance'); return false;">
                            <i class="fas fa-screwdriver-wrench"></i><span>Maintenance</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_DatabaseBackup" runat="server" ToolTip="DatabaseBackup" onclick="navigateTo('?Form=DatabaseBackup'); return false;">
                            <i class="fas fa-database"></i><span>Database Backup</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_DatabaseRestore" runat="server" ToolTip="DatabaseRestore" onclick="navigateTo('?Form=DatabaseRestore'); return false;">
                            <i class="fa-solid fa-rotate-left"></i><span>Database Restore</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- SECTION: SETTINGS -->
                <details class="menu-group" id="group_Settings" runat="server">
                    <summary class="menu-header" title="Settings">
                        <i class="fas fa-gear"></i>
                        <span>Settings</span>
                        <i class="fas fa-chevron-down arrow"></i>
                    </summary>
                    <div class="menu-sub-items">
                        <asp:HyperLink ID="HyperLink_PricingSettings" runat="server" ToolTip="PricingSettings" onclick="navigateTo('?Form=PricingSettings'); return false;">
                            <i class="fas fa-cash-register"></i><span>Pricing Setting</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_PointsSettings" runat="server" ToolTip="PointsSettings" onclick="navigateTo('?Form=PointsSettings'); return false;">
                            <i class="fas fa-coins"></i><span>Points Setting</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_AutoCreditSettings" runat="server" ToolTip="AutoCreditSettings" onclick="navigateTo('?Form=AutoCreditSettings'); return false;">
                            <i class="fas fa-credit-card"></i><span>Auto Credit Setting</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_WallPaper" runat="server" ToolTip="Wallpaper" onclick="navigateTo('?Form=Wallpaper'); return false;">
                            <i class="fas fa-image"></i><span>Wallpaper</span>
                        </asp:HyperLink>
                        <asp:HyperLink ID="HyperLink_Config" runat="server" ToolTip="Config" onclick="navigateTo('?Form=Config'); return false;">
                            <i class="fas fa-code"></i><span>Config</span>
                        </asp:HyperLink>
                    </div>
                </details>

                <!-- HELP & UPDATES -->
                <div class="menu-item">
                    <asp:HyperLink ID="HyperLink_Commits" runat="server" ToolTip="GitHubCommitsFeed" onclick="navigateTo('?Form=GitHubCommitsFeed'); return false;">
                        <i class="fab fa-github"></i><span>Latest Updates</span>
                    </asp:HyperLink>
                </div>
                <div class="menu-item">
                    <asp:HyperLink ID="HyperLink_HowToUse" runat="server" ToolTip="HowToUse" onclick="navigateTo('?Form=HowToUse'); return false;">
                        <i class="fas fa-book-open"></i><span>How To Use</span>
                    </asp:HyperLink>
                </div>
            </div>

            <!-- FIXED SIDEBAR FOOTER: COMMUNITY LINKS -->
            <div class="sidebar-footer" aria-label="Community">
                <div class="sidebar-footer-label">Community</div>
                <div class="sidebar-community-links">
                    <a href="https://www.messenger.com/j/v9jdf9JWxjK-ejxN" target="_blank" rel="noopener noreferrer" class="community-link community-link-chat" title="Join Messenger Group Chat">
                        <i class="fab fa-facebook-messenger"></i>
                        <span>Group Chat</span>
                        <i class="fas fa-arrow-up-right-from-square external-icon" aria-hidden="true"></i>
                    </a>
                    <a href="https://www.facebook.com/groups/1439896814140440" target="_blank" rel="noopener noreferrer" class="community-link community-link-group" title="Join Facebook Group">
                        <i class="fab fa-facebook"></i>
                        <span>FB Group</span>
                        <i class="fas fa-arrow-up-right-from-square external-icon" aria-hidden="true"></i>
                    </a>
                </div>
            </div>
        </div>

        <!-- Main Wrapper -->
        <div class="main-wrapper" id="mainWrapper">
            <!-- Topbar -->
            <div class="topbar">
                <div class="topbar-left">
                    <button class="toggle-btn" id="toggleBtn" title="Toggle sidebar">
                        <i class="fas fa-bars"></i>
                    </button>
                </div>

                <div class="topbar-right">
                    <!-- SERVER VERSION STATUS BADGE -->
                    <div class="version-status-badge status-checking" id="serverVersionBadge" runat="server" title="Checking server version...">
                        <span class="version-dot"></span>
                        <span class="version-text" id="serverVersionText" runat="server">Checking version...</span>
                    </div>

                    <!-- NOTIFICATION BELL CONTAINER -->
                    <div class="notification-wrapper" id="notificationWrapper">
                        <button class="notification-btn" id="notifBellBtn" title="Notifications">
                            <i class="fas fa-bell"></i>
                            <span class="notification-badge d-none" id="notifBadge">0</span>
                        </button>
                        <div class="notification-dropdown" id="notifDropdown">
                            <div class="notif-header">
                                <span>Notifications</span>
                                <button type="button" class="notif-clear-btn" id="clearNotifsBtn">Clear All</button>
                            </div>
                            <div class="notif-list" id="notifList">
                                <div class="notif-empty" id="emptyNotifMsg">No new messages</div>
                            </div>
                        </div>
                    </div>
                    <button class="theme-toggle" id="themeToggle" title="Toggle dark mode">
                        <i class="fas fa-moon"></i>
                    </button>
                    <div class="user-menu">
                        <div class="bnet-dropdown" tabindex="0">
                            <div class="user-menu bnet-dropdown-toggle" style="background-color: var(--bg-light-secondary)!important; color: var(--text-light)!important; border: none!important; cursor: pointer">
                                <div class="user-avatar">
                                    <asp:Label ID="Label_InitialName" runat="server" Text=""></asp:Label>
                                </div>
                                <div style="font-size: 13px;">
                                    <div style="font-weight: 600; color: var(--text-light);">
                                        <asp:Label ID="label_FullName" runat="server" Text=""></asp:Label>
                                    </div>
                                    <div style="color: var(--text-light-secondary); font-size: 12px;">Admin</div>
                                </div>
                                <i class="fas fa-chevron-down" style="font-size: 10px; margin-left: 4px;"></i>
                            </div>

                            <div class="bnet-dropdown-menu">
                                <a runat="server" id="ResetPassword" class="bnet-dropdown-item">
                                    <i class="fas fa-key"></i>
                                    <span>Change Password</span>
                                </a>
                                <a href="BNetPage.aspx?Logout=true" class="bnet-dropdown-item">
                                    <i class="fas fa-right-from-bracket"></i>
                                    <span>Logout</span>
                                </a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Main Content -->
            <div class="main-content">
                <form runat="server" id="MainForm">
                    <asp:ScriptManager ID="ScriptManager1" EnableCdn="false" EnablePageMethods="true" EnablePartialRendering="true" AsyncPostBackTimeout="99999999" ScriptMode="Release" ValidateRequestMode="Enabled" EnableScriptLocalization="true" EnableScriptGlobalization="true" LoadScriptsBeforeUI="false" CompositeScript-ScriptMode="Release" CompositeScript-ResourceUICultures="Release" runat="server"></asp:ScriptManager>
                    <asp:PlaceHolder ID="PlaceHolder_Container" runat="server"></asp:PlaceHolder>
                    <uc1:ChatMessage runat="server" ID="ChatMessage" />
                </form>
            </div>
        </div>
    </div>

    <!-- Floating Chat Ticket Launcher -->
    <div class="floating-ticket-widget" id="floatingTicketWidget">
        <div class="floating-ticket-popover" id="floatingTicketPopover" role="dialog" aria-label="Ticket Support">
            <div class="floating-ticket-header">
                <span>Ticket Support</span>
                <button type="button" class="floating-ticket-close" id="floatingTicketClose" aria-label="Close ticket launcher">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <div class="floating-ticket-body">
                <p>Need to report an issue or track a GitHub ticket?</p>
                <a href="?Form=Tickets" class="btn btn-primary floating-ticket-go" onclick="navigateTo('?Form=Tickets'); return false;">
                    <i class="fa-solid fa-ticket"></i>
                    <span>Open Tickets</span>
                </a>
            </div>
        </div>
        <button type="button" class="floating-ticket-btn" id="floatingTicketBtn" title="Tickets" aria-label="Open Tickets">
            <i class="fa-solid fa-comments"></i>
            <span class="floating-ticket-label">Tickets</span>
        </button>
    </div>
</body>
</html>
