<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Tickets.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Tickets" %>

<asp:UpdatePanel ID="UpdatePanel_Tickets" runat="server">
    <ContentTemplate>
        <asp:LinkButton ID="LinkButton_Refresh" runat="server" OnClick="LinkButton_Refresh_Click" CssClass="d-none" />

        <!-- Summary Cards (matches Users.ascx) -->
        <div class="cards-grid cards-grid-compact">
            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-ticket"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Total Tickets</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_TotalTickets" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="positive-sm">GitHub</span>
            </div>

            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-circle-dot"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Open Tickets</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_OpenTickets" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status green">Open</span>
            </div>

            <div class="card card-compact">
                <div class="card-inline-content">
                    <div class="card-icon-sm">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                    <div class="card-details">
                        <span class="card-title-sm">Closed Tickets</span>
                        <span class="card-value-sm">
                            <asp:Label ID="Label_ClosedTickets" runat="server" Text="0"></asp:Label>
                        </span>
                    </div>
                </div>
                <span class="bnet-badge-status blue">Closed</span>
            </div>
        </div>

        <!-- Tickets Table -->
        <div class="bnet-table-wrapper">
            <div class="bnet-table-toolbar">
                <div class="toolbar-filters">
                    <div class="search-box">
                        <asp:TextBox ID="TextBox_Search" runat="server" CssClass="search-input" AutoPostBack="True" OnTextChanged="Filter_Changed" placeholder="Search #, title, or label..." />
                    </div>
                    <div class="search-box" style="min-width: 160px!important">
                        <asp:DropDownList ID="DropDownList_StateFilter" runat="server" CssClass="form-control bnet-select" AutoPostBack="True" OnSelectedIndexChanged="Filter_Changed">
                            <asp:ListItem Value="all" Text="All States" Selected="True" />
                            <asp:ListItem Value="open" Text="Open Only" />
                            <asp:ListItem Value="closed" Text="Closed Only" />
                        </asp:DropDownList>
                    </div>
                </div>
                <div class="toolbar-actions">
                    <a href="?Form=TicketCreate" class="btn btn-primary" onclick="navigateTo('?Form=TicketCreate'); return false;">+ New Ticket
                    </a>
                </div>
            </div>

            <div class="bnet-table-container">
                <asp:GridView ID="GridView_Tickets" runat="server" ShowHeaderWhenEmpty="true"
                    AutoGenerateColumns="False" CssClass="bnet-table" GridLines="None"
                    AllowPaging="True" PageSize="15"
                    OnPageIndexChanging="GridView_Tickets_PageIndexChanging"
                    OnRowCommand="GridView_Tickets_RowCommand">

                    <PagerSettings Mode="NumericFirstLast" FirstPageText="&laquo;" LastPageText="&raquo;" PreviousPageText="&lsaquo;" NextPageText="&rsaquo;" PageButtonCount="5" />
                    <PagerStyle CssClass="bnet-pagination" HorizontalAlign="Center" />

                    <Columns>
                        <asp:TemplateField HeaderText="Action" ItemStyle-Width="130px">
                            <ItemTemplate>
                                <div class="bnet-dropdown" tabindex="0">
                                    <button type="button" class="bnet-dropdown-toggle">
                                        Command <i class="fa-solid fa-chevron-down"></i>
                                    </button>
                                    <div class="bnet-dropdown-menu">
                                        <a href='<%# "?Form=TicketDetails&number=" + Eval("Number") %>'
                                            class="bnet-dropdown-item"
                                            onclick="navigateTo(this.getAttribute('href')); return false;">
                                            <i class="fa-solid fa-eye"></i>View Details
                                        </a>
                                        <asp:LinkButton ID="LinkButton_ToggleState" runat="server"
                                            CssClass="bnet-dropdown-item"
                                            CommandName='<%# string.Equals(Convert.ToString(Eval("State")), "open", StringComparison.OrdinalIgnoreCase) ? "CloseTicket" : "ReopenTicket" %>'
                                            CommandArgument='<%# Eval("Number") %>'>
                                            <i class="fa-solid fa-rotate"></i>
                                            <%# string.Equals(Convert.ToString(Eval("State")), "open", StringComparison.OrdinalIgnoreCase) ? "Close Ticket" : "Reopen Ticket" %>
                                        </asp:LinkButton>
                                        <a href='<%# Eval("HtmlUrl") %>' target="_blank" rel="noopener" class="bnet-dropdown-item">
                                            <i class="fab fa-github"></i>Open on GitHub
                                        </a>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="#" ItemStyle-Width="90px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Number" runat="server" Text='<%# "#" + Eval("Number") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Title" ItemStyle-Width="320px">
                            <ItemTemplate>
                                <a href='<%# "?Form=TicketDetails&number=" + Eval("Number") %>'
                                    style="font-weight: 600; text-decoration: none; color: inherit;"
                                    onclick="navigateTo(this.getAttribute('href')); return false;"><%# Eval("Title") %></a>
                                <div class="card-footer" style="white-space: pre-line;"><%# Eval("BodyPreview") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="State" ItemStyle-Width="120px">
                            <ItemTemplate>
                                <span class='<%# string.Equals(Convert.ToString(Eval("State")), "open", StringComparison.OrdinalIgnoreCase) ? "bnet-badge-status green" : "bnet-badge-status blue" %>'>
                                    <%# Eval("State") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Requester" ItemStyle-Width="190px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Requester" runat="server" Text='<%# Eval("Requester") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Labels" ItemStyle-Width="180px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Labels" runat="server" Text='<%# Eval("LabelsText") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Created" ItemStyle-Width="180px">
                            <ItemTemplate>
                                <asp:Label ID="Label_Created" runat="server" Text='<%# Eval("CreatedAt") %>'></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
            <asp:Panel ID="Panel_Pagination" runat="server" />
        </div>
    </ContentTemplate>
</asp:UpdatePanel>
