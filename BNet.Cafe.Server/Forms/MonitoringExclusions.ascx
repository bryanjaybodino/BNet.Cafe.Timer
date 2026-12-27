<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="MonitoringExclusions.ascx.cs" Inherits="BNet.Cafe.Server.Forms.MonitoringExclusions" %>
<%@ Register Src="~/Forms/Modals/MonitoringExclusionDelete.ascx" TagPrefix="uc" TagName="MonitoringExclusionDelete" %>

<asp:UpdatePanel ID="UpdatePanel1" runat="server" UpdateMode="Conditional">
    <ContentTemplate>
        <asp:HiddenField ID="HiddenField_DBId" runat="server" />

        <div class="pricing-settings-wrapper" style="width: 100%;">
            <div class="pricing-container" style="display: flex; flex-direction: column; width: 100%; gap: 20px;">
                <!-- Inline Top Form Panel -->
                <div class="pricing-form-panel" style="width: 100%;">
                    <div class="form-card">
                        <h2 class="form-section-title" style="padding-bottom: 15px;">
                            <i class="fa-solid fa-filter-circle-xmark"></i>Monitoring Exclusions
                        </h2>

                        <!-- Responsive Form Container -->
                        <div class="stockin-form-grid">
                            <!-- Word to Exclude -->
                            <div class="form-group">
                                <label for="TextBox_ContainWord">
                                    Contain Word <span class="required-badge">*</span>
                                </label>
                                <asp:TextBox ID="TextBox_ContainWord" runat="server"
                                    CssClass="form-control pricing-input" placeholder="e.g. chrome, notepad" MaxLength="255"></asp:TextBox>
                            </div>

                            <!-- Action Buttons -->
                            <div class="form-actions">
                                <asp:LinkButton ID="LinkButton_Cancel" OnClick="LinkButton_Cancel_Click"
                                    CssClass="btn btn-secondary btn-responsive" runat="server">
                                    <i class="fa fa-times-circle"></i> Clear
                                </asp:LinkButton>
                                <asp:LinkButton ID="LinkButton_Submit" OnClick="LinkButton_Submit_Click"
                                    CssClass="btn btn-primary btn-responsive" runat="server">
                                    <i class="fa fa-save"></i> Save Exclusion
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- 100% Width Grid Panel with Pagination Template -->
                <div class="pricing-grid-panel" style="width: 100%;">
                    <div class="grid-card">
                        <div class="grid-header">
                            <h2 class="grid-title"><i class="fa-solid fa-list"></i>Exclusion List</h2>
                        </div>

                        <div class="bnet-table-wrapper" style="width: 100%;">
                            <div class="bnet-table-container pricing-grid-container" style="width: 100%;">
                                <asp:GridView ID="GridView_MonitoringExclusions" runat="server" AutoGenerateColumns="False"
                                    GridLines="None" CssClass="bnet-table pricing-table" Style="width: 100%;"
                                    AllowPaging="True" OnPageIndexChanging="GridView_MonitoringExclusions_PageIndexChanging"
                                    OnRowCommand="GridView_MonitoringExclusions_RowCommand">

                                    <PagerSettings Mode="NumericFirstLast" FirstPageText="&laquo;" LastPageText="&raquo;" PreviousPageText="&lsaquo;" NextPageText="&rsaquo;" PageButtonCount="5" />
                                    <PagerStyle CssClass="bnet-pagination" HorizontalAlign="Center" />

                                    <Columns>
                                        <asp:BoundField DataField="DBId" HeaderText="ID" />
                                        <asp:BoundField DataField="DBContainWord" HeaderText="Contain Word" />
                                        <asp:BoundField DataField="DBDateCreated" HeaderText="Date" />
                                        <asp:BoundField DataField="DBTimeCreated" HeaderText="Time" />
                                        <asp:TemplateField HeaderText="Actions">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="LinkButton_Edit" runat="server"
                                                    CssClass="btn btn-sm btn-warning"
                                                    CommandName="EditRow"
                                                    CommandArgument='<%# Eval("DBId") %>'>
                                                    <i class="fa-solid fa-pen-to-square"></i>
                                                </asp:LinkButton>
                                                <button type="button" class="btn btn-sm btn-danger"
                                                    onclick='openMonitoringExclusionDeleteModal("<%# Eval("DBId") %>", "<%# Eval("DBContainWord") %>")'>
                                                    <i class="fa-solid fa-trash-can"></i>
                                                </button>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>
                                </asp:GridView>
                            </div>
                            <asp:Panel ID="Panel_Pagination" runat="server" />
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Monitoring Exclusion Delete Modal -->
        <uc:MonitoringExclusionDelete ID="MonitoringExclusionDeleteModal" runat="server" />
    </ContentTemplate>
</asp:UpdatePanel>