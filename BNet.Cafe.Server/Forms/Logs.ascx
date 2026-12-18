<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Logs.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Logs" %>
<asp:UpdatePanel ID="UpdatePanel1" runat="server">
    <ContentTemplate>
        <asp:LinkButton ID="LinkButton_Refresh" runat="server"></asp:LinkButton>
        <div class="cards-grid cards-grid-compact">
            <!-- Total Logs Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-list-check"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Total Logs</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_TotalLogs" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="positive-sm">Combined</span>
            </div>

            <!-- Balance Logs Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-wallet"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Balance Logs</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_TotalBalances" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status green">TopUps / Credits</span>
            </div>

            <!-- Rental Logs Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-desktop"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Rental Logs</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_TotalRentals" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status blue">PC Sessions</span>
            </div>

            <!-- Combined Income Card -->
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-peso-sign"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Total Income</span>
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
                        <asp:TextBox ID="TextBox_Search" runat="server" CssClass="search-input" AutoPostBack="True" OnTextChanged="TextBox_Search_TextChanged" placeholder="Search computer, customer, or description..." />
                    </div>
                    <div class="search-box" style="min-width: 170px!important">
                        <asp:DropDownList ID="DropDownList_Source" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Text="ALL LOGS" Value=" "></asp:ListItem>
                            <asp:ListItem Text="BALANCE" Value="BALANCE"></asp:ListItem>
                            <asp:ListItem Text="RENTAL" Value="RENTAL"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="search-box" style="min-width: 180px!important">
                        <asp:DropDownList ID="DropDownList_Status" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" runat="server" CssClass="form-control bnet-select">
                            <asp:ListItem Text="FOR COLLECTION" Value="FALSE"></asp:ListItem>
                            <asp:ListItem Text="COLLECTED" Value="TRUE"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="search-box" style="min-width: 150px!important">
                        <asp:DropDownList ID="DropDownList_IsDeleted" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" runat="server" CssClass="form-control bnet-select">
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
                        <asp:TemplateField HeaderText="Id" ItemStyle-Width="110px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBId" runat="server" Text='<%# Eval("DBId") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Source" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBSource").ToString() == "BALANCE" ? "bnet-badge-status green" : "bnet-badge-status blue" %>'>
                                    <asp:Label ID="Label_DBSource" runat="server" Text='<%# Eval("DBSource") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Computer" ItemStyle-Width="150px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBComputerName").ToString() == "--" ? "bnet-badge-status gray" : "bnet-badge-status blue" %>'>
                                    <asp:Label ID="Label_DBComputerName" runat="server" Text='<%# Eval("DBComputerName") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Customer" ItemStyle-Width="190px">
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

                        <asp:TemplateField HeaderText="Description" ItemStyle-Width="220px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBDescription" runat="server" Text='<%# Eval("DBDescription") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Duration" ItemStyle-Width="140px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBFormattedDuration" runat="server" Text='<%# Eval("DBFormattedDuration") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Before" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <span class="bnet-badge-status blue">
                                    <asp:Label ID="Label_DBFormattedBefore" runat="server" Text='<%# Eval("DBFormattedBefore") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="After" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <span class='<%# Eval("DBFormattedAfter").ToString().StartsWith("-") ? "bnet-badge-status red" : "bnet-badge-status green" %>'>
                                    <asp:Label ID="Label_DBFormattedAfter" runat="server" Text='<%# Eval("DBFormattedAfter") %>'></asp:Label>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Free Time" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBFormattedFreeTime" runat="server" Text='<%# Eval("DBFormattedFreeTime") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Amount" ItemStyle-Width="140px">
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

                        <asp:TemplateField HeaderText="Date & Time" ItemStyle-Width="210px">
                            <ItemTemplate>
                                <asp:Label ID="Label_DBDateCreated_DBTimeCreated" runat="server" Text='<%# string.Format("{0} - {1}", Eval("DBDateCreated"), Eval("DBTimeCreated")) %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
            <asp:Panel ID="Panel_Pagination" runat="server" />
        </div>
    </ContentTemplate>
</asp:UpdatePanel>
