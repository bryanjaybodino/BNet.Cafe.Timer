<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="UserBonus.ascx.cs" Inherits="BNet.Cafe.Server.Forms.UserBonus" %>
<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:HiddenField ID="HiddenField_Role" runat="server" />
        <asp:Panel ID="Panel_Form" runat="server">
            <div class="bnet-table-wrapper" style="width: 100%; padding: 10px 12px;">

                <!-- Header -->
                <div class="content-header" style="margin-bottom: 10px; border-bottom: 1px solid var(--border-light); padding-bottom: 8px;">
                    <h1 style="display: flex; align-items: center; gap: 8px; font-size: 17px; font-weight: 700; color: var(--text-light); margin: 0;">
                        <i class="fa-solid fa-wallet" style="color: var(--primary);"></i>
                        Bonus Credit
                    </h1>
                    <p style="color: var(--text-light-secondary); font-size: 12px; margin: 2px 0 0 0;">
                        Enter bonus credit for your loyal member.
                    </p>
                </div>

                <!-- User Details Banner -->
                <div class="card card-compact" style="display: flex; justify-content: space-between; align-items: center; gap: 10px; background: var(--bg-light-secondary); border: 1px solid var(--border-light); border-radius: 10px; padding: 10px 14px; margin-bottom: 10px; box-shadow: 0 1px 2px rgba(0,0,0,0.04);">
                    <div class="card-inline-content" style="display: flex; align-items: center; gap: 10px;">
                        <div class="card-icon-sm" style="width: 34px; height: 34px; border-radius: 8px; background: var(--bg-light-tertiary); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 1rem;">
                            <i class="fa-solid fa-user"></i>
                        </div>
                        <div class="card-details" style="display: flex; flex-direction: column;">
                            <span class="card-title-sm" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); font-weight: 600;">Account User</span>
                            <span class="card-value-sm" style="font-size: 14px; font-weight: 600; color: var(--text-light); margin: 1px 0;">
                                <asp:Label ID="Label_UserName" runat="server" Text="Loading User..."></asp:Label>
                            </span>
                            <span class="card-footer" style="font-size: 11px; color: var(--text-light-secondary);">
                                <asp:Label ID="Label_UserEmail" runat="server" Text="--"></asp:Label>
                            </span>
                        </div>
                    </div>
                    <div class="card-details" style="text-align: right; background: var(--bg-light-tertiary); padding: 7px 12px; border-radius: 8px; border: 1px solid var(--border-light);">
                        <span class="card-title-sm" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); font-weight: 600; display: block; margin-bottom: 1px;">Current Balance</span>
                        <span class="card-value-sm" style="font-size: 16px; font-weight: 700; color: var(--primary);">
                            <asp:Label ID="Label_CurrentBalance" runat="server" Text="0 Mins"></asp:Label>
                        </span>
                    </div>
                </div>

                <!-- Amount Row -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 8px 12px; align-items: end; margin-bottom: 10px; width: 100%;">
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="<%= TextBox_Amount.ClientID %>" style="display: block; font-weight: 600; font-size: 12.5px; margin-bottom: 4px; color: var(--text-light);">Amount Paid (₱) <span style="color: #ef4444; font-weight: 700;">*</span></label>
                        <asp:TextBox ID="TextBox_Amount" runat="server" CssClass="form-control" Text="0.00" TextMode="Number" step="1" min="0" oninput="NumberOnly(this); calculateTimeFromAmount();" Style="width: 100%;"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 0;">
                        <label style="display: block; font-weight: 600; font-size: 12.5px; margin-bottom: 4px; color: var(--text-light);">Quick Amount</label>
                        <div style="display: flex; width: 100%; gap: 4px;">
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(-50);">-50</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(-20);">-20</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(-10);">-10</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(-5);">-5</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(5);">+5</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(10);">+10</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(20);">+20</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(50);">+50</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustAmountQuick(100);">+100</button>
                        </div>
                    </div>
                </div>

                <!-- Equivalent Duration Row -->
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 8px 12px; align-items: end; margin-bottom: 10px; width: 100%;">
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="<%= TextBox_Duration.ClientID %>" style="display: block; font-weight: 600; font-size: 12.5px; margin-bottom: 4px; color: var(--text-light);">Equivalent Duration (Minutes)</label>
                        <asp:TextBox ID="TextBox_Duration" runat="server" CssClass="form-control" Text="0" TextMode="Number" min="0" oninput="NumberOnly(this); calculateAmountFromTime();" Style="width: 100%;"></asp:TextBox>
                    </div>

                    <div class="form-group" style="margin-bottom: 0;">
                        <label style="display: block; font-weight: 600; font-size: 12.5px; margin-bottom: 4px; color: var(--text-light);">Quick Duration</label>
                        <div style="display: flex; width: 100%; gap: 4px;">
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(-60);">-1h</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(-30);">-30m</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(-15);">-15m</button>
                            <button type="button" class="btn btn-sm btn-danger" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(-5);">-5m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(5);">+5m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(15);">+15m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(30);">+30m</button>
                            <button type="button" class="btn btn-sm btn-secondary" style="flex: 1 1 0; padding: 4px 3px; font-size: 11.5px;" onclick="adjustDurationQuick(60);">+1h</button>
                        </div>
                    </div>
                </div>

                <!-- Conversion Preview Card -->
                <div class="card" style="background: var(--bg-light-secondary); border: 1px solid var(--border-light); border-radius: 10px; margin-bottom: 10px; padding: 11px 14px;">
                    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px;">
                        <div>
                            <span class="card-title-sm" style="display: block; font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); margin-bottom: 2px; font-weight: 600;">Formatted Credit Time</span>
                            <strong id="display_FormattedTime" style="font-size: 1.2rem; color: var(--primary); font-weight: 700;">0 hrs 0 mins</strong>
                        </div>
                        <div style="text-align: right;">
                            <span class="card-title-sm" style="display: block; font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px; color: var(--text-light-secondary); margin-bottom: 2px; font-weight: 600;">Total Charge</span>
                            <strong id="display_TotalAmount" style="font-size: 1.2rem; color: #10b981; font-weight: 700;">₱ 0.00</strong>
                        </div>
                    </div>
                </div>

                <!-- Description / Remarks -->
                <div class="form-group" style="margin-bottom: 10px;">
                    <label for="<%= TextBox_Description.ClientID %>" style="display: block; font-weight: 600; font-size: 12.5px; margin-bottom: 4px; color: var(--text-light);">Description / Remarks</label>
                    <asp:TextBox ID="TextBox_Description" runat="server" Enabled="false" CssClass="form-control" Text="Bonus Credit" Style="width: 100%;"></asp:TextBox>
                </div>

                <!-- Notice regarding currently logged-in users -->
                <div style="font-size: 11.5px; color: #f59e0b; display: flex; align-items: center; gap: 6px; background: rgba(245, 158, 11, 0.1); padding: 7px 10px; border-radius: 6px; border: 1px solid rgba(245, 158, 11, 0.2); margin-bottom: 10px;">
                    <i class="fa-solid fa-circle-info"></i>
                    <span><strong>Note:</strong> If the user is currently logged in, the added bonus time will not automatically reflect on their active session.</span>
                </div>

                <!-- Action Buttons -->
                <div class="form-grid-action" style="margin-top: 4px;">
                    <span onclick="navigateTo('BNetPage.aspx?Form=Users')" class="btn btn-secondary">Back</span>
                    <asp:LinkButton ID="LinkButton_Submit" OnClick="LinkButton_Submit_Click" CssClass="btn btn-primary" OnClientClick="return Validate();" runat="server">
                        <i class="fa fa-save"></i> Save Changes
                    </asp:LinkButton>
                </div>

            </div>
        </asp:Panel>
    </ContentTemplate>
</asp:UpdatePanel>