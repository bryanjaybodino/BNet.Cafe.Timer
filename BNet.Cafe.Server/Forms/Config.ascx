<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Config.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Config" %>

<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <!-- Hidden field to track and preserve the active tab across postbacks -->
        <asp:HiddenField ID="hfActiveTab" runat="server" Value="tab-timer" />

        <div class="bnet-table-wrapper">
            <div class="content-header" style="margin-bottom: 24px;">
                <h1 style="font-size: 20px; display: flex; align-items: center; gap: 8px;">
                    <i class="fa-solid fa-sliders" style="color: var(--primary);"></i>Client Configuration
                </h1>
                <p>Manage system behaviors, timers, and client feature switches.</p>
            </div>

            <!-- Global Comshop Name Bar Above Tabs -->
            <div class="comshop-banner">
                <div class="comshop-banner-info">
                    <div class="comshop-banner-icon">
                        <i class="fa-solid fa-store"></i>
                    </div>
                    <div>
                        <label for="<%= TextBox_ComshopName.ClientID %>" class="comshop-banner-title">Comshop Name</label>
                        <span class="comshop-banner-desc">Displayed across client terminals, timers, and shop headers.</span>
                    </div>
                </div>
                <div class="comshop-banner-input-wrap">
                    <asp:TextBox ID="TextBox_ComshopName" runat="server" CssClass="form-control comshop-banner-input" placeholder="Enter Comshop Name" MaxLength="100"></asp:TextBox>
                </div>
            </div>

            <!-- Tab Navigation Headers -->
            <div class="config-tabs">
                <button type="button" class="config-tab-btn active" onclick="switchConfigTab(event, 'tab-timer')">
                    <i class="fa-solid fa-stopwatch"></i>Timer Config
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-gamemenu')">
                    <i class="fa-solid fa-gamepad"></i>Game Menu
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-autocredit')">
                    <i class="fa-solid fa-coins"></i>Auto Credit
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-loginpenalty')">
                    <i class="fa-solid fa-gavel"></i>Login Penalty
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-operatingtime')">
                    <i class="fa-solid fa-business-time"></i>Operating Time
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-kiosk')">
                    <i class="fa-solid fa-cash-register"></i>Kiosk
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-bypass')">
                    <i class="fa-solid fa-user-shield"></i>Login Bypass
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-community')">
                    <i class="fa-solid fa-users"></i>Community
                </button>
                <button type="button" class="config-tab-btn" onclick="switchConfigTab(event, 'tab-others')">
                    <i class="fa-solid fa-gear"></i>Others
                </button>
            </div>

            <div class="card">

                <!-- ==========================================
                   TAB 1: BNET TIMER CONFIG SECTION
                   ========================================== -->
                <div id="tab-timer" class="config-tab-pane active">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-stopwatch" style="color: var(--primary);"></i>BNet Timer Config
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure core system accounts, time zones, and timer features.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= DropDownList_TimeZone.ClientID %>">Server/Client Time Zone <span class="required">*</span></label>
                        <asp:DropDownList ID="DropDownList_TimeZone" runat="server" CssClass="form-control bnet-select" />
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= DropDownList_TimerSizeMode.ClientID %>">Timer Size Mode</label>
                        <asp:DropDownList ID="DropDownList_TimerSizeMode" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Value="STANDARD" Text="Standard"></asp:ListItem>
                            <asp:ListItem Value="MINI" Text="Mini"></asp:ListItem>
                            <asp:ListItem Value="TOPMOST" Text="Topmost"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_AutoShutDownInterval.ClientID %>">Auto Shutdown Interval (Seconds) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_AutoShutDownInterval" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="300" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_MinimumLoginTime.ClientID %>">Minimum Login Time (Minutes) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_MinimumLoginTime" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="1" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_MinimumTransferTime.ClientID %>">Minimum Transfer Time (Minutes) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_MinimumTransferTime" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="1" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_OpenTimeStartingAmount.ClientID %>">Open Time Starting Amount</label>
                        <asp:TextBox ID="TextBox_OpenTimeStartingAmount" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="0.00" MaxLength="20"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 2: GAME MENU SECTION
                   ========================================== -->
                <div id="tab-gamemenu" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-gamepad" style="color: var(--primary);"></i>Game Menu
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure comshop branding and built-in game menu launcher features.</p>
                    </div>
                    <div class="form-group" style="margin-bottom: 20px;">
                        <label>Tutorial Link</label>
                        <div style="display: flex; align-items: center; gap: 12px; margin-top: 4px;">
                            <a href="https://www.youtube.com/watch?v=fdFyozXMbss" target="_blank" class="btn-youtube-tutorial">
                                <i class="fa-brands fa-youtube" style="color: #ff0000; font-size: 16px;"></i>
                                <span>Watch Game Menu Tutorial</span>
                                <i class="fa-solid fa-external-link-alt" style="font-size: 11px; opacity: 0.7; margin-left: 4px;"></i>
                            </a>
                        </div>
                        <span style="font-size: 11px; color: var(--text-light-secondary); display: block; margin-top: 6px;">Opens a step-by-step video guide on how to configure and use the game menu.
                        </span>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_EnableGameMenu.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Enable Game Menu</span>
                                <span class="toggle-desc">Enable or disable the built-in game launcher menu on client terminals.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_EnableGameMenu" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= DropDownList_LayoutMode.ClientID %>">Layout Mode</label>
                        <asp:DropDownList ID="DropDownList_LayoutMode" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Value="GRID" Text="Grid"></asp:ListItem>
                            <asp:ListItem Value="CAROUSEL" Text="Carousel"></asp:ListItem>
                            <asp:ListItem Value="ICON" Text="Icon"></asp:ListItem>
                            <asp:ListItem Value="CIRCLE" Text="Circle"></asp:ListItem>
                            <asp:ListItem Value="LIST" Text="List"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_EnableMinimize.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Enable Minimize</span>
                                <span class="toggle-desc">Allow client users to minimize the game menu window.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_EnableMinimize" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_EnableWindowsKey.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Enable Windows Key</span>
                                <span class="toggle-desc">Allow using the Windows key while the game menu is open.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_EnableWindowsKey" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 3: AUTO CREDIT SECTION
                   ========================================== -->
                <div id="tab-autocredit" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-coins" style="color: var(--primary);"></i>Auto Credit
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure automated birthday point credits for VIPs and members.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_VIPBirthdayCredits.ClientID %>">VIP Birthday Credits (Auto Credit Points for VIPs)</label>
                        <asp:TextBox ID="TextBox_VIPBirthdayCredits" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="0" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_MemberBirthdayCredits.ClientID %>">Member Birthday Credits (Auto Credit Points for Members)</label>
                        <asp:TextBox ID="TextBox_MemberBirthdayCredits" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="0" MaxLength="10"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 3B: LOGIN PENALTY SECTION
                   ========================================== -->
                <div id="tab-loginpenalty" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-gavel" style="color: var(--primary);"></i>Login Penalty
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure minimum session duration and time deduction penalties upon login/session rules.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_LoginPenaltyMinimumMinutes.ClientID %>">Login Penalty Minimum Minutes</label>
                        <asp:TextBox ID="TextBox_LoginPenaltyMinimumMinutes" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="0" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_LoginPenaltyDeductionMinutes.ClientID %>">Login Penalty Deduction Minutes</label>
                        <asp:TextBox ID="TextBox_LoginPenaltyDeductionMinutes" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="0" MaxLength="10"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 4: OPERATING TIME SECTION
                   ========================================== -->
                <div id="tab-operatingtime" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-business-time" style="color: var(--primary);"></i>Operating Time
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure automated shop operating hours and shutdown closing alarms.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_EnableScheduler.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Enable Scheduler</span>
                                <span class="toggle-desc">Turn on automated closing hours schedule configuration.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_EnableScheduler" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_OpeningTime.ClientID %>">Opening Time</label>
                        <asp:TextBox ID="TextBox_OpeningTime" runat="server" CssClass="form-control" TextMode="Time" placeholder="08:00" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_ClosingTime.ClientID %>">Closing Time</label>
                        <asp:TextBox ID="TextBox_ClosingTime" runat="server" CssClass="form-control" TextMode="Time" placeholder="22:00" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_ClosingTimeMessage.ClientID %>">Closing Time Message</label>
                        <asp:TextBox ID="TextBox_ClosingTimeMessage" TextMode="MultiLine" Rows="2" runat="server" CssClass="form-control" placeholder="Message to display when closing"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_WarningTime.ClientID %>">Warning Time (Minutes Before Closing)</label>
                        <asp:TextBox ID="TextBox_WarningTime" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="15" MaxLength="5"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_WarningTimeMessage.ClientID %>">Warning Time Message</label>
                        <asp:TextBox ID="TextBox_WarningTimeMessage" TextMode="MultiLine" Rows="2" runat="server" CssClass="form-control" placeholder="Warning message text"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 5: KIOSK SECTION
                   ========================================== -->
                <div id="tab-kiosk" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-cash-register" style="color: var(--primary);"></i>Kiosk Configuration
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure kiosk timers and hardware display settings.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_KioskScreenLockTimer.ClientID %>">Screen Lock Timer (Seconds) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_KioskScreenLockTimer" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="15" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_KioskInsertBillTimer.ClientID %>">Insert Bill Timer (Seconds) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_KioskInsertBillTimer" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="5" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_KioskIdleTimer.ClientID %>">Kiosk Idle Timer (Seconds) <span class="required">*</span></label>
                        <asp:TextBox ID="TextBox_KioskIdleTimer" oninput="NumberOnly(this);" TextMode="Number" runat="server" CssClass="form-control" placeholder="10" MaxLength="10"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= DropDownList_KioskType.ClientID %>">Kiosk Type</label>
                        <asp:DropDownList ID="DropDownList_KioskType" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Value="NO COINSLOT" Text="NO COINSLOT"></asp:ListItem>
                            <asp:ListItem Value="WITH MONITOR" Text="WITH MONITOR"></asp:ListItem>
                            <asp:ListItem Value="WITHOUT MONITOR" Text="WITHOUT MONITOR"></asp:ListItem>
                        </asp:DropDownList>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_KioskBillChanger.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Bill Changer</span>
                                <span class="toggle-desc">Enable or disable bill changer functionality on the kiosk.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_KioskBillChanger" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 6: LOGIN BYPASS SECTION
                   ========================================== -->
                <div id="tab-bypass" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-user-shield" style="color: var(--primary);"></i>Login Bypass
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure username and password used to bypass client login (defaults to BNetAdmin / @12345).</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_LoginBypassUsername.ClientID %>">Login Bypass Username</label>
                        <asp:TextBox ID="TextBox_LoginBypassUsername" runat="server" CssClass="form-control" placeholder="BNetAdmin" MaxLength="100"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_LoginBypassPassword.ClientID %>">Login Bypass Password</label>
                        <asp:TextBox ID="TextBox_LoginBypassPassword" runat="server" CssClass="form-control" placeholder="@12345" MaxLength="100"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 7B: COMMUNITY OF THE COMSHOP SECTION
                   ========================================== -->
                <div id="tab-community" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-users" style="color: var(--primary);"></i>Community of the Comshop
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Configure community links for your comshop.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_MessengerLink.ClientID %>">Messenger Link</label>
                        <asp:TextBox ID="TextBox_MessengerLink" runat="server" CssClass="form-control" placeholder="https://m.me/yourcomshop" MaxLength="500"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= TextBox_FacebookLink.ClientID %>">Facebook Link</label>
                        <asp:TextBox ID="TextBox_FacebookLink" runat="server" CssClass="form-control" placeholder="https://facebook.com/yourcomshop" MaxLength="500"></asp:TextBox>
                    </div>
                </div>

                <!-- ==========================================
                   TAB 8: OTHERS SECTION
                   ========================================== -->
                <div id="tab-others" class="config-tab-pane">
                    <div style="margin-bottom: 20px;">
                        <h3 style="font-size: 16px; font-weight: 600; color: var(--text-light); display: flex; align-items: center; gap: 8px;">
                            <i class="fa-solid fa-gear" style="color: var(--primary);"></i>Others
                        </h3>
                        <p style="font-size: 12px; color: var(--text-light-secondary);">Additional account, admin session, and desktop display options.</p>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_DesktopSlideShow.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Desktop Slide Show</span>
                                <span class="toggle-desc">Enable background desktop image slideshow when idle.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_DesktopSlideShow" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_AccountCreationAllowed.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Account Creation Allowed</span>
                                <span class="toggle-desc">Enable or disable client-side user account registration.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_AccountCreationAllowed" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_AdminAutoLogout.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Admin Auto Logout</span>
                                <span class="toggle-desc">Automatically log out admin sessions when idle or inactive.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_AdminAutoLogout" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_ResetShutdownCountdown.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Reset Shutdown Countdown</span>
                                <span class="toggle-desc">Automatically reset timer on user interaction.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_ResetShutdownCountdown" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>

                    <div class="form-group" style="margin-bottom: 20px;">
                        <label for="<%= CheckBox_EnableVoucher.ClientID %>" class="toggle-label">
                            <div class="toggle-text">
                                <span class="toggle-title">Enable Voucher</span>
                                <span class="toggle-desc">Enable or disable voucher redemption on client terminals.</span>
                            </div>
                            <label class="switch">
                                <asp:CheckBox ID="CheckBox_EnableVoucher" runat="server" />
                                <span class="slider round"></span>
                            </label>
                        </label>
                    </div>
                </div>
                <!-- ========================================== -->

                <div class="form-grid-action" style="margin-top: 24px;">
                    <asp:LinkButton ID="LinkButton_PatchDB" OnClick="LinkButton_PatchDB_Click" CssClass="btn btn-secondary" OnClientClick="return startPatchDatabase();" runat="server">
                        <i class="fa fa-database"></i> Patch Database
                    </asp:LinkButton>
                    <asp:LinkButton ID="LinkButton_Submit" OnClick="LinkButton_Submit_Click" CssClass="btn btn-primary" OnClientClick="return ValidateConfig();" runat="server">
                        <i class="fa fa-save"></i> Save Configuration
                    </asp:LinkButton>
                </div>
            </div>
        </div>
    </ContentTemplate>
</asp:UpdatePanel>