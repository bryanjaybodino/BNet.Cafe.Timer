<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="SpinWheel.ascx.cs" Inherits="BNet.Cafe.Server.Forms.SpinWheel" %>
<%@ Register Src="~/Forms/Modals/SpinWheelPoints.ascx" TagPrefix="uc1" TagName="SpinWheelPoints" %>


<asp:UpdatePanel ID="UpdatePanel_SpinWheel" runat="server" UpdateMode="Conditional">
    <ContentTemplate>
        <asp:HiddenField ID="HiddenField_SlicesJson" runat="server" ClientIDMode="Static" Value="[5,8,10,13,15,20]" />
        <asp:HiddenField ID="HiddenField_MembersJson" runat="server" ClientIDMode="Static" Value="[]" />
        <asp:HiddenField ID="HiddenField_SelectedMember" runat="server" ClientIDMode="Static" Value="" />
        <asp:HiddenField ID="HiddenField_SelectedUserId" runat="server" ClientIDMode="Static" Value="" />
        <asp:HiddenField ID="HiddenField_SelectedRole" runat="server" ClientIDMode="Static" Value="" />
        <asp:HiddenField ID="HiddenField_WonPoints" runat="server" ClientIDMode="Static" Value="" />
        <asp:HiddenField ID="HiddenField_WonMember" runat="server" ClientIDMode="Static" Value="" />
        <asp:LinkButton ID="Button_CommitSpinResult" runat="server" OnClick="Button_CommitSpinResult_Click" CssClass="d-none" />

        <div class="bnet-spin-layout">
            <!-- Left Panel: Top Member List Table -->
            <div class="bnet-spin-panel">
                <div class="bnet-panel-header">
                    <div>
                        <h3 class="bnet-panel-title">Top Member List</h3>
                        <p class="bnet-panel-subtitle">Click any row or checkbox to select 1 member, calculate unbiased points, and spin.</p>
                    </div>
                </div>

                <div class="bnet-control-group">
                    <div class="bnet-inline-filters">
                        <div class="bnet-filter-field">
                            <label for="<%= DropDownList_MemberUserType.ClientID %>" class="bnet-mini-label">Role</label>
                            <asp:DropDownList ID="DropDownList_MemberUserType" runat="server"
                                CssClass="form-control bnet-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="DropDownList_MemberUserType_SelectedIndexChanged">
                                <asp:ListItem Text="ALL USERS" Value="ALL"></asp:ListItem>
                                <asp:ListItem Text="MEMBER" Value="MEMBER"></asp:ListItem>
                                <asp:ListItem Text="VIP" Value="VIP"></asp:ListItem>
                            </asp:DropDownList>
                        </div>

                        <div class="bnet-filter-field">
                            <label for="<%= TextBox_MemberDateRange.ClientID %>" class="bnet-mini-label">Date Range</label>
                            <asp:TextBox ID="TextBox_MemberDateRange" runat="server"
                                CssClass="bnet-datepicker"
                                data-mode="range"
                                AutoPostBack="true"
                                OnTextChanged="TextBox_MemberDateRange_TextChanged" />
                        </div>

                        <div class="bnet-filter-field bnet-filter-field-narrow">
                            <label for="<%= DropDownList_FloorPercent.ClientID %>" class="bnet-mini-label">Points (%)</label>
                            <asp:DropDownList ID="DropDownList_FloorPercent" runat="server"
                                CssClass="form-control bnet-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="DropDownList_FloorPercent_SelectedIndexChanged">
                                <asp:ListItem Text="1%" Value="1" Selected="True"></asp:ListItem>
                                <asp:ListItem Text="2%" Value="2"></asp:ListItem>
                                <asp:ListItem Text="3%" Value="3"></asp:ListItem>
                                <asp:ListItem Text="4%" Value="4"></asp:ListItem>
                                <asp:ListItem Text="5%" Value="5"></asp:ListItem>
                                <asp:ListItem Text="6%" Value="6"></asp:ListItem>
                                <asp:ListItem Text="7%" Value="7"></asp:ListItem>
                                <asp:ListItem Text="8%" Value="8"></asp:ListItem>
                                <asp:ListItem Text="9%" Value="9"></asp:ListItem>
                                <asp:ListItem Text="10%" Value="10"></asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>
                </div>

                <div class="bnet-control-group">
                    <div class="bnet-selection-toolbar" style="margin-bottom: 8px;">
                        <span class="bnet-control-label" style="margin-bottom: 0;">Eligible Members (Click Row to Select)</span>
                        <div class="bnet-quick-actions">
                            <asp:LinkButton ID="LinkButton_ClearMembers" runat="server"
                                CssClass="bnet-mini-btn danger"
                                OnClick="LinkButton_ClearMembers_Click">Clear</asp:LinkButton>
                        </div>
                    </div>

                    <div class="bnet-table-container bnet-member-table-wrap">
                        <asp:GridView ID="GridView_TopMembers" runat="server"
                            AutoGenerateColumns="False"
                            GridLines="None"
                            ShowHeaderWhenEmpty="false"
                            CssClass="bnet-table bnet-member-select-table"
                            DataKeyNames="DBName"
                            OnRowDataBound="GridView_TopMembers_RowDataBound">
                            <Columns>
                                <asp:TemplateField HeaderText="Pick" ItemStyle-Width="56px">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CheckBox_SelectMember" runat="server"
                                            CssClass="bnet-row-checkbox"
                                            Checked="false"
                                            AutoPostBack="true"
                                            OnCheckedChanged="CheckBox_SelectMember_CheckedChanged"
                                            data-member='<%# Eval("DBName") %>' />
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Customer">
                                    <ItemTemplate>
                                        <asp:Label ID="Label_MemberName" runat="server" Text='<%# Eval("DBName") %>'></asp:Label>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Type" ItemStyle-Width="105px">
                                    <ItemTemplate>
                                        <span class='<%# Eval("DBRole").ToString().ToUpper() == "VIP" ? "bnet-badge-status yellow" : "bnet-badge-status green" %>'>
                                            <%# Eval("DBRole") %>
                                        </span>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Top-Ups" ItemStyle-Width="90px">
                                    <ItemTemplate>
                                        <%# Eval("DBTotalTransactions") %>
                                    </ItemTemplate>
                                </asp:TemplateField>

                                <asp:TemplateField HeaderText="Total Top-Up" ItemStyle-Width="125px">
                                    <ItemTemplate>
                                        ₱<%# Eval("DBTotalAmount") %>
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                            <EmptyDataTemplate>
                                <div class="bnet-empty-state">
                                    <i class="fa-solid fa-inbox bnet-empty-state-icon"></i>
                                    <div>No Item</div>
                                </div>
                            </EmptyDataTemplate>
                        </asp:GridView>
                    </div>

                    <asp:Label ID="Label_MemberFilterError" runat="server"
                        CssClass="bnet-error-msg"
                        Visible="false" />
                </div>

                <!-- Selected Member & Calculated Points Summary -->
                <div class="bnet-control-group" style="margin-bottom: 0;">
                    <span class="bnet-control-label">Selected Member</span>

                    <div class="bnet-member-points-card" style="margin-top: 0;">
                        <div>
                            <span class="bnet-points-meta-label">Member:</span>
                            <asp:Label ID="Label_SelectedMemberName" runat="server" CssClass="bnet-points-meta-value" Text="None" />
                        </div>
                        <div>
                            <span class="bnet-points-meta-label">Total Top-Up:</span>
                            <asp:Label ID="Label_SelectedTopUp" runat="server" CssClass="bnet-points-meta-value" Text="₱0.00" />
                        </div>
                        <div>
                            <span class="bnet-points-meta-label">Calculated Points:</span>
                            <asp:Label ID="Label_CalculatedPoints" runat="server" CssClass="bnet-points-highlight" Text="0 pts" />
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right Panel: Wheel Stage -->
            <div class="bnet-spin-panel">
                <div class="bnet-panel-header">
                    <div>
                        <h3 class="bnet-panel-title">Spin Wheel</h3>
                        <p class="bnet-panel-subtitle">Wheel slices scale automatically to the selected member's points.</p>
                    </div>
                </div>

                <div class="bnet-wheel-stage">
                    <div class="bnet-wheel-pointer">&#9660;</div>

                    <div class="bnet-wheel-canvas-wrap">
                        <canvas id="bnetSpinCanvas" width="380" height="380"></canvas>
                        <div class="bnet-wheel-center-cap">SPIN</div>
                    </div>

                    <div class="bnet-spin-actions">
                        <button type="button" id="Button_SpinNow" class="bnet-spin-btn" onclick="bnetStartSpin();">
                            <i class="fa-solid fa-rotate"></i>
                            <span>Spin Now</span>
                        </button>
                    </div>

                    <div id="bnetSpinResultBanner" class="bnet-result-banner">
                        <asp:Label ID="Label_SpinStatus" runat="server" Text="Click a row in the table and click Spin Now." />
                    </div>
                </div>
            </div>
        </div>
        <uc1:SpinWheelPoints runat="server" ID="SpinWheelPoints" />
        <script type="text/javascript">
            window.bnetSpinIds = {
                slicesId: "HiddenField_SlicesJson",
                membersId: "HiddenField_MembersJson",
                selectedMemberHiddenId: "HiddenField_SelectedMember",
                selectedMemberLabelId: "<%= Label_SelectedMemberName.ClientID %>",
                selectedUserId: "HiddenField_SelectedUserId",
                selectedRole: "HiddenField_SelectedRole",
                selectedTopUpId: "<%= Label_SelectedTopUp.ClientID %>",
                calculatedPointsId: "<%= Label_CalculatedPoints.ClientID %>",
                userTypeId: "<%= DropDownList_MemberUserType.ClientID %>",
                dateRangeId: "<%= TextBox_MemberDateRange.ClientID %>",
                floorPercentId: "<%= DropDownList_FloorPercent.ClientID %>",
                wonPointsId: "HiddenField_WonPoints",
                wonMemberId: "HiddenField_WonMember",
                commitUniqueId: "<%= Button_CommitSpinResult.UniqueID %>"
            };
        </script>
    </ContentTemplate>
</asp:UpdatePanel>