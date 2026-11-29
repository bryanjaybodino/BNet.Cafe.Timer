<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Rentals.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Rentals" %>
<%@ Register Src="~/Forms/Modals/RentalDelete.ascx" TagPrefix="uc" TagName="RentalDelete" %>

<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:LinkButton ID="LinkButton_Refresh" runat="server"></asp:LinkButton>
        <div class="cards-grid cards-grid-compact">
            <!-- Total Transactions Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-receipt"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Total Transactions</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_TotalTransactions" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="positive-sm">Overall</span>
            </div>

            <!-- Registered Users Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-users"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Users</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Users" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status green">Members</span>
            </div>

            <!-- Walk-In Guests Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-user-clock"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Walk In</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_WalkIn" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status gray">Guests</span>
            </div>

            <!-- Total Income Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-peso-sign"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Income</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_Income" runat="server" Text="₱0.00"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status yellow">Revenue</span>
            </div>
        </div>
        <div class="bnet-table-wrapper">
            <div class="bnet-table-toolbar">
                <div class="toolbar-filters">
                    <div class="search-box">
                        <asp:TextBox ID="TextBox_Search" runat="server" CssClass="search-input" AutoPostBack="True" OnTextChanged="TextBox_Search_TextChanged" placeholder="Search computer or customer..." />
                    </div>
                    <div class="search-box" style="min-width: 200px!important">
                        <asp:DropDownList ID="DropDownList_Status" AutoPostBack="true" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Text="FOR COLLECTION" Value="FALSE"></asp:ListItem>
                            <asp:ListItem Text="COLLECTED" Value="TRUE"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="search-box" style="min-width: 200px!important">
                        <asp:DropDownList ID="DropDownList_IsDeleted" AutoPostBack="true" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Text="ACTIVE" Value="FALSE"></asp:ListItem>
                            <asp:ListItem Text="DELETED" Value="TRUE"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>



                <asp:TextBox ID="TextBox_DateRage" AutoPostBack="true" CssClass="bnet-datepicker" data-mode="range" runat="server"></asp:TextBox>
            </div>

            <!-- Scrollable container wrapper -->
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
                                        <a onclick="openDeleteModal('<%# Eval("DBId") %>', '<%# Eval("DBId") %>')" class="bnet-dropdown-item text-danger">
                                            <i class="fa-solid fa-trash"></i>Delete
                                        </a>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Id" ItemStyle-Width="180px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBId" runat="server" Text='<%# Eval("DBId") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Computer" ItemStyle-Width="180px">
                            <ItemTemplate>
                                <span class="bnet-badge-status blue">
                                    <asp:Label ID="Label_DBComputerName" runat="server" Text='<%# Eval("DBComputerName") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="Customer" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBName").ToString() == "Guest / Walk-in" ? "bnet-badge-status gray" : "bnet-badge-status blue" %>'>
                                    <asp:Label ID="Label_DBName" runat="server" Text='<%# Eval("DBName") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="Email" ItemStyle-Width="200px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBEmail" runat="server" Text='<%# Eval("DBEmail") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Duration" ItemStyle-Width="150px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBFormattedDuration" runat="server" Text='<%# Eval("DBFormattedDuration") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Free Time" ItemStyle-Width="150px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBFormattedFreeTime" runat="server" Text='<%# Eval("DBFormattedFreeTime") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Amount Paid" ItemStyle-Width="150px">
                            <ItemTemplate>
                                <span class="bnet-badge-status yellow">
                                    <asp:Label ID="Label_DBAmount" runat="server" Text='<%# string.Format("₱{0}", Eval("DBAmount")) %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Created By" ItemStyle-Width="160px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBCreatedByName").ToString() == "System / Unknown" ? "bnet-badge-status gray" : "bnet-badge-status green" %>'>
                                    <asp:Label ID="Label_DBCreatedByName" runat="server" Text='<%# Eval("DBCreatedByName") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Date & Time Created" ItemStyle-Width="220px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBDateCreated_DBTimeCreated" runat="server" Text='<%# string.Format("{0} - {1}", Eval("DBDateCreated"), Eval("DBTimeCreated")) %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Deleted By" ItemStyle-Width="160px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBDeletedByName").ToString() == "--" ? "bnet-badge-status gray" : "bnet-badge-status red" %>'>
                                    <asp:Label ID="Label_DBDeletedByName" runat="server" Text='<%# Eval("DBDeletedByName") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Date & Time Deleted" ItemStyle-Width="220px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBDateDeleted_DBTimeDeleted" runat="server" Text='<%# string.IsNullOrEmpty(Eval("DBDateDeleted") as string) ? "--" : string.Format("{0} - {1}", Eval("DBDateDeleted"), Eval("DBTimeDeleted")) %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
            <asp:Panel ID="Panel_Pagination" runat="server" />
        </div>

        <uc:RentalDelete runat="server" ID="RentalDeleteModal" />
    </ContentTemplate>
</asp:UpdatePanel>