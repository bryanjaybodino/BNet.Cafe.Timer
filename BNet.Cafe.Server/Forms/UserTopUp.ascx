<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="UserTopUp.ascx.cs" Inherits="BNet.Cafe.Server.Forms.UserTopUp" %>
<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:HiddenField ID="HiddenField_Role" runat="server" />
        <asp:Panel ID="Panel_Form" runat="server">
            <div class="bnet-table-wrapper" style="width: 100%; padding: 12px 14px;">

                <!-- Header -->
                <div class="content-header" style="margin-bottom: 12px; border-bottom: 1px solid var(--border-light); padding-bottom: 10px;">
                    <h1 style="display: flex; align-items: center; gap: 8px; font-size: 18px; font-weight: 700; color: var(--text-light); margin: 0;">
                        <i class="fa-solid fa-wallet" style="color: var(--primary);"></i>
                        Top-Up & Deduction
                    </h1>
                    <p style="color: var(--text-light-secondary); font-size: 13px; margin: 3px 0 0 0;">
                        Manage user balance by adding top-up credits or deducting balance securely.
                    </p>
                </div>

                <!-- User Details Banner -->
                <div class="card card-compact" style="display: flex; justify-content: space-between; align-items: center; gap: 12px; background: var(--bg-light-secondary); border: 1px solid var(--border-light); border-radius: 10px; padding: 12px 16px; margin-bottom: 12px; box-shadow: 0 1px 2px rgba(0,0,0,0.04);">
                    <div class="card-inline-content" style="display: flex; align-items: center; gap: 12px;">
                        <div class="card-icon-sm" style="width: 38px; height: 38px; border-radius: 9px; background: var(--bg-light-tertiary); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 1.05rem;">
                            <i class="fa-solid fa-user"></i>
                        </div>
                        <div class="card-details" style="display: flex; flex-direction: column;">
                            <span class="card-title-sm" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); font-weight: 600;">Account User</span>
                            <span class="card-value-sm" style="font-size: 15px; font-weight: 600; color: var(--text-light); margin: 1px 0;">
                                <asp:Label ID="Label_UserName" runat="server" Text="Loading User..."></asp:Label>
                            </span>
                            <span class="card-footer" style="font-size: 12px; color: var(--text-light-secondary);">
                                <asp:Label ID="Label_UserEmail" runat="server" Text="--"></asp:Label>
                            </span>
                        </div>
                    </div>
                    <div class="card-details" style="text-align: right; background: var(--bg-light-tertiary); padding: 8px 14px; border-radius: 8px; border: 1px solid var(--border-light);">
                        <span class="card-title-sm" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); font-weight: 600; display: block; margin-bottom: 2px;">Current Balance</span>
                        <span class="card-value-sm" style="font-size: 17px; font-weight: 700; color: var(--primary);">
                            <asp:Label ID="Label_CurrentBalance" runat="server" Text="0 Mins"></asp:Label>
                        </span>
                    </div>
                </div>

                <!-- Transaction Type Row -->
                <div class="form-group" style="margin-bottom: 12px; width: 100%;">
                    <label for="<%= DropDownList_Type.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Transaction Type</label>
                    <asp:DropDownList ID="DropDownList_Type" runat="server" CssClass="form-control bnet-select" AutoPostBack="true" OnSelectedIndexChanged="DropDownList_Type_SelectedIndexChanged" Style="width: 100%;">
                        <asp:ListItem Text="Top-Up (Add Credit)" Value="TopUp" Selected="True" />
                        <asp:ListItem Text="Deduction (Subtract Balance)" Value="Deduction" />
                    </asp:DropDownList>
                </div>

                <!-- Amount Row -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 10px 14px; align-items: end; margin-bottom: 12px; width: 100%;">
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="<%= TextBox_Amount.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Amount (₱) <span style="color: #ef4444; font-weight: 700;">*</span></label>
                        <asp:TextBox ID="TextBox_Amount" runat="server" CssClass="form-control" Text="0.00" TextMode="Number" step="1" min="0" oninput="NumberOnly(this); calculateTimeFromAmount();" Style="width: 100%;"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 0;">
                        <label style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Quick Amount</label>
                        <div style="display: flex; width: 100%; gap: 5px;">
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(-50);">-50</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(-20);">-20</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(-10);">-10</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(-5);">-5</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(5);">+5</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(10);">+10</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(20);">+20</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(50);">+50</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustAmountQuick(100);">+100</button>
                        </div>
                    </div>
                </div>

                <!-- Equivalent Duration Row -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 10px 14px; align-items: end; margin-bottom: 14px; width: 100%;">
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="<%= TextBox_Duration.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Equivalent Duration (Minutes)</label>
                        <asp:TextBox ID="TextBox_Duration" runat="server" CssClass="form-control" Text="0" TextMode="Number" min="0" oninput="NumberOnly(this); calculateAmountFromTime();" Style="width: 100%;"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 0;">
                        <label style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Quick Duration</label>
                        <div style="display: flex; width: 100%; gap: 5px;">
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(-60);">-1h</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(-30);">-30m</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(-15);">-15m</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(-5);">-5m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(5);">+5m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(15);">+15m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(30);">+30m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 5px 4px; font-size: 12px;" onclick="adjustDurationQuick(60);">+1h</button>
                        </div>
                    </div>
                </div>

                <!-- Conversion Preview Card -->
                <div class="card" style="background: var(--bg-light-secondary); border: 1px solid var(--border-light); border-radius: 10px; margin-bottom: 14px; padding: 14px 16px;">
                    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;">
                        <div>
                            <span class="card-title-sm" style="display: block; font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); margin-bottom: 2px; font-weight: 600;">Formatted Credit/Deduct Time</span>
                            <strong id="display_FormattedTime" style="font-size: 1.35rem; color: var(--primary); font-weight: 700;">0 hrs 0 mins</strong>
                        </div>
                        <div style="text-align: right;">
                            <span class="card-title-sm" style="display: block; font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); margin-bottom: 2px; font-weight: 600;">Total Charge/Deduction</span>
                            <strong id="display_TotalAmount" style="font-size: 1.35rem; color: #10b981; font-weight: 700;">₱ 0.00</strong>
                        </div>
                    </div>
                </div>

                <!-- Description / Remarks -->
                <div class="form-group" style="margin-bottom: 12px; display: none;">
                    <label for="<%= TextBox_Description.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 5px; color: var(--text-light);">Description / Remarks</label>
                    <asp:TextBox ID="TextBox_Description" runat="server" Enabled="false" CssClass="form-control" Text="Top-Up Load Credit" Style="width: 100%;"></asp:TextBox>
                </div>

                <!-- Active Session Warning Panel (Critical Red Theme with Button) -->
                <asp:Panel ID="Panel_ActiveSessionWarning" runat="server" Visible="false" CssClass="card" Style="background-color: rgba(239, 68, 68, 0.08); border: 1px solid #f87171; border-left: 4px solid #ef4444; border-radius: 8px; padding: 10px 14px; margin-bottom: 12px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap;">
                        <div style="display: flex; align-items: center; gap: 10px;">
                            <i class="fa-solid fa-triangle-exclamation" style="font-size: 1.1rem; color: #ef4444;"></i>
                            <div style="font-size: 13px; color: #991b1b;">
                                <strong style="font-weight: 600; color: #7f1d1d;">User Already Logged In</strong> — Active session detected.
                            </div>
                        </div>
                        <asp:HyperLink ID="HyperLink_ViewRental" runat="server" CssClass="btn btn-danger" Style="padding: 5px 11px; font-size: 12px; display: inline-flex; align-items: center; gap: 6px; text-decoration: none;">
                            <i class="fa-solid fa-desktop"></i>Manage
                            <asp:Label ID="Label_LoggedInClientName" runat="server" Text="PC-01"></asp:Label>
                        </asp:HyperLink>
                    </div>
                </asp:Panel>

                <!-- Action Buttons -->
                <div class="form-grid-action" style="margin-top: 6px;">
                    <span onclick="navigateTo('BNetPage.aspx?Form=Users')" class="btn btn-secondary">Back</span>
                    <asp:LinkButton ID="LinkButton_Submit" OnClick="LinkButton_Submit_Click" CssClass="btn btn-primary" OnClientClick="return Validate();" runat="server">
                        <i class="fa fa-save"></i> Save Changes
                    </asp:LinkButton>
                </div>

            </div>
        </asp:Panel>
    </ContentTemplate>
</asp:UpdatePanel>