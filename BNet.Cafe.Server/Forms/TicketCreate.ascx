<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="TicketCreate.ascx.cs" Inherits="BNet.Cafe.Server.Forms.TicketCreate" %>

<asp:UpdatePanel ID="UpdatePanel_TicketCreate" runat="server">
    <ContentTemplate>
        <div class="tkt-shell">
            <!-- Header -->
            <div class="tkt-hero">
                <div class="tkt-hero-left">
                    <div class="tkt-hero-icon">
                        <i class="fa-solid fa-ticket"></i>
                    </div>
                    <div>
                        <h2 class="tkt-hero-title">Create Support Ticket</h2>
                        <div class="tkt-hero-meta">
                            <span class="tkt-pill">
                                <i class="fab fa-github"></i>
                                <asp:Label ID="Label_RepoInfo" runat="server" Text=""></asp:Label>
                            </span>
                            <span>Synced directly to GitHub Issues</span>
                        </div>
                    </div>
                </div>

                <a href="?Form=Tickets" class="btn btn-secondary" onclick="navigateTo('?Form=Tickets'); return false;">
                    <i class="fa-solid fa-arrow-left"></i>
                    <span>Back to Tickets</span>
                </a>
            </div>

            <!-- Main Form -->
            <div class="card tkt-card">
                <div class="tkt-grid-2">
                    <div class="tkt-field">
                        <label for="<%= TextBox_Title.ClientID %>">Ticket Title <span style="color: #ef4444;">*</span></label>
                        <asp:TextBox ID="TextBox_Title" runat="server" CssClass="form-control" MaxLength="200"
                            placeholder="e.g., PC-04 timer freezes after top-up" />
                    </div>

                    <div class="tkt-field">
                        <label for="<%= DropDownList_Priority.ClientID %>">Priority / Category</label>
                        <asp:DropDownList ID="DropDownList_Priority" runat="server" CssClass="bnet-select" Style="width: 100%;">
                            <asp:ListItem Value="priority:low" Text="Low Priority" />
                            <asp:ListItem Value="priority:medium" Text="Medium Priority" Selected="True" />
                            <asp:ListItem Value="priority:high" Text="High Priority" />
                            <asp:ListItem Value="bug" Text="Bug Report" />
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="tkt-field">
                    <label for="<%= TextBox_Body.ClientID %>">Description <span style="color: #ef4444;">*</span></label>
                    <asp:TextBox ID="TextBox_Body" runat="server" CssClass="form-control tkt-textarea" TextMode="MultiLine" Rows="5"
                        placeholder="Describe what happened, steps to reproduce, station/unit ID, and expected behavior..." />
                    <span class="tkt-hint">Public repository: avoid passwords, customer emails, billing details, or PII.</span>
                </div>

                <div class="tkt-field">
                    <label>Screenshots &amp; Attachments</label>
                    <div class="tkt-dropzone" id="tktDropzone">
                        <asp:FileUpload ID="FileUpload_Images" runat="server" CssClass="tkt-file-input-hidden"
                            AllowMultiple="True" accept="image/png,image/jpeg,image/gif,image/webp" />
                        <div class="tkt-dropzone-icon">
                            <i class="fa-solid fa-cloud-arrow-up"></i>
                        </div>
                        <div class="tkt-dropzone-title">Drop images here or click to browse</div>
                        <div class="tkt-dropzone-sub">PNG, JPG, GIF, WEBP • Up to 5 MB each • Multiple files supported</div>
                    </div>

                    <div class="tkt-preview-bar" id="tktPreviewBar">
                        <span id="tktFileCount">0 files selected</span>
                        <button type="button" class="btn btn-secondary" id="tktClearFilesBtn" style="padding: 5px 10px; font-size: 12px;">
                            <i class="fa-solid fa-trash"></i>Clear Selection
                        </button>
                    </div>
                    <div class="tkt-preview-grid" id="tktPreviewGrid"></div>
                </div>

                <div class="tkt-footer-bar">
                    <span class="tkt-hint">
                        <i class="fa-solid fa-shield-halved"></i>
                        Attachments commit to <code>ticket-attachments/</code> on GitHub.
                    </span>
                    <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                        <asp:LinkButton ID="Button_CreateTicket" Style="width: 100%!important" runat="server" CssClass="btn btn-primary"
                            OnClick="Button_CreateTicket_Click" OnClientClick="return Validate();">
                            <i class="fa fa-save"></i>Submit Ticket
                        </asp:LinkButton>
                    </div>
                </div>
                <div style="padding: 10px;"></div>
            </div>
        </div>
    </ContentTemplate>
    <Triggers>
        <asp:PostBackTrigger ControlID="Button_CreateTicket" />
    </Triggers>
</asp:UpdatePanel>
