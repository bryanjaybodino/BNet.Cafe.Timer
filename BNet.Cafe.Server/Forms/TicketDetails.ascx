<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="TicketDetails.ascx.cs" Inherits="BNet.Cafe.Server.Forms.TicketDetails" %>

<asp:UpdatePanel ID="UpdatePanel_TicketDetails" runat="server">
    <ContentTemplate>
        <div class="td-shell">
            <div class="td-card">
                <div class="td-header">
                    <div>
                        <h2 class="td-title">
                            <asp:Label ID="Label_Title" runat="server" Text="Ticket Details" />
                        </h2>
                        <div class="td-meta" style="margin-top: 6px;">
                            <asp:Label ID="Label_StateBadge" runat="server" CssClass="bnet-badge-status green" Text="open" />
                            <asp:Label ID="Label_Meta" runat="server" Text="" />
                        </div>
                    </div>
                    <div style="display: flex; gap: 8px; flex-wrap: wrap;">
                        <a href="?Form=Tickets" class="btn btn-secondary" onclick="navigateTo('?Form=Tickets'); return false;">
                            <i class="fa-solid fa-arrow-left"></i>Back
                        </a>
                        <asp:Button ID="Button_ToggleState" runat="server" CssClass="btn btn-secondary" Text="Close Ticket" OnClick="Button_ToggleState_Click" />
                        <asp:HyperLink ID="HyperLink_GitHub" runat="server" CssClass="btn btn-secondary" Target="_blank" rel="noopener">
                            GitHub
                        </asp:HyperLink>
                    </div>
                </div>

                <div class="td-body"><asp:Literal ID="Literal_Body" runat="server" /></div>

                <asp:Repeater ID="Repeater_Attachments" runat="server">
                    <HeaderTemplate>
                        <div class="td-images">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <a href='<%# Container.DataItem %>' target="_blank" rel="noopener">
                            <img src='<%# Container.DataItem %>' alt="Attachment" />
                        </a>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
            </div>

            <div class="td-card">
                <h3 style="margin: 0; font-size: 16px;">Replies &amp; Activity</h3>
                <asp:Repeater ID="Repeater_Comments" runat="server">
                    <ItemTemplate>
                        <div class="td-comment">
                            <div class="td-comment-head">
                                <strong><%# Eval("AuthorDisplay") %></strong>
                                <span><%# Eval("CreatedAt") %></span>
                            </div>
                            <div class="td-body"><%# Eval("BodyHtml") %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <div style="display: flex; flex-direction: column; gap: 10px; margin-top: 6px;">
                    <asp:TextBox ID="TextBox_Reply" runat="server" CssClass="form-control td-textarea" TextMode="MultiLine"
                        placeholder="Write a reply to this ticket..." />
                    <div style="display: flex; justify-content: flex-end;">
                        <asp:Button ID="Button_PostReply" runat="server" style="width:100%!important" CssClass="btn btn-primary" Text="Post Reply" OnClick="Button_PostReply_Click" />
                    </div>
                </div>
            </div>
        </div>
    </ContentTemplate>
</asp:UpdatePanel>