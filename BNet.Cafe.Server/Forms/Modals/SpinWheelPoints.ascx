<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="SpinWheelPoints.ascx.cs" Inherits="BNet.Cafe.Server.Forms.Modals.SpinWheelPoints" %>

<asp:UpdatePanel ID="UpdatePanel_SpinWheelPoints" runat="server" UpdateMode="Conditional">
    <ContentTemplate>
        <asp:HiddenField ID="HiddenField_PointsUserId" runat="server" />
        <asp:HiddenField ID="HiddenField_PointsUserName" runat="server" />
        <asp:HiddenField ID="HiddenField_PointsUserRole" runat="server" />

        <!-- BNet SpinWheelPoints Modal -->
        <div id="spinWheelPointsModal" class="bnet-modal-overlay">
            <div class="bnet-modal-container" style="max-width: 540px; width: 95%;">
                <div class="bnet-modal-header">
                    <h3 class="bnet-modal-title">
                        <i class="fa-solid fa-coins" style="color: var(--primary); margin-right: 6px;"></i>
                        Add Points
                    </h3>
                    <span class="bnet-modal-close" onclick="closeSpinWheelPointsModal()">&times;</span>
                </div>

                <div class="bnet-modal-body">
                    <!-- Target Member Banner -->
                    <div style="display: flex; justify-content: space-between; align-items: center; gap: 12px; background: var(--bg-light-secondary); border: 1px solid var(--border-light); border-radius: 10px; padding: 12px 14px; margin-bottom: 16px;">
                        <div style="display: flex; align-items: center; gap: 10px; min-width: 0;">
                            <div style="width: 38px; height: 38px; border-radius: 8px; background: var(--bg-light-tertiary); color: var(--primary); display: flex; align-items: center; justify-content: center; flex-shrink: 0;">
                                <i class="fa-solid fa-user"></i>
                            </div>
                            <div style="min-width: 0;">
                                <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 0.04em; color: var(--text-light-secondary); font-weight: 600;">
                                    Target Member
                                </div>
                                <div id="spinWheelPointsTargetName" style="font-size: 15px; font-weight: 700; color: var(--text-light); white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                    <asp:Label ID="Label_PointsMemberName" runat="server" Text="--"></asp:Label>
                                </div>
                            </div>
                        </div>

                        <div style="text-align: right; flex-shrink: 0;">
                            <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 0.04em; color: var(--text-light-secondary); font-weight: 600;">
                                Role
                            </div>
                            <div style="font-size: 14px; font-weight: 700; color: var(--primary);">
                                <asp:Label ID="Label_PointsMemberRole" runat="server" Text="MEMBER"></asp:Label>
                            </div>
                        </div>
                    </div>

                    <!-- Points Input -->
                    <div style="display: grid; grid-template-columns: 1fr; gap: 12px; margin-bottom: 14px;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label for="<%= TextBox_Points.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 6px; color: var(--text-light);">
                                Points to Add <span style="color: #ef4444;">*</span>
                            </label>
                            <asp:TextBox ID="TextBox_Points" runat="server"
                                CssClass="form-control"
                                Text="0"
                                TextMode="Number"
                                min="1"
                                Enabled="false"
                                oninput="spinWheelPointsSanitizeInt(this); spinWheelPointsUpdatePreview();"
                                Style="width: 100%;" />
                        </div>
                    </div>

                    <!-- Preview Summary -->
                    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; background: var(--bg-light-tertiary); border: 1px solid var(--border-light); border-radius: 10px; padding: 12px 14px; margin-bottom: 14px;">
                        <div>
                            <span style="display: block; font-size: 11px; text-transform: uppercase; letter-spacing: 0.04em; color: var(--text-light-secondary); font-weight: 600;">Awarded Points
                            </span>
                            <strong id="spinWheelPointsFormattedValue" style="font-size: 1.2rem; color: var(--primary); font-weight: 700;">0 pts
                            </strong>
                        </div>
                    </div>

                    <!-- Remarks / Description -->
                    <div class="form-group" style="margin-bottom: 12px;">
                        <label for="<%= TextBox_PointsDescription.ClientID %>" style="display: block; font-weight: 600; font-size: 13px; margin-bottom: 6px; color: var(--text-light);">
                            Description / Remarks
                        </label>
                        <asp:TextBox ID="TextBox_PointsDescription" runat="server"
                            CssClass="form-control"
                            Text="Spin Wheel Points"
                            MaxLength="150" 
                            Enabled="false" 
                            Style="width: 100%;" />
                    </div>

                    <div id="spinWheelPointsValidationMsg" class="bnet-error-msg" style="display: none; margin-top: 4px; margin-bottom: 10px;"></div>
                </div>

                <div class="bnet-modal-footer">
                    <button type="button" class="btn btn-secondary" onclick="closeSpinWheelPointsModal()">Cancel</button>
                    <asp:LinkButton ID="LinkButton_SubmitPoints" runat="server"
                        CssClass="btn btn-primary"
                        OnClientClick="return validateAndDisableSpinWheelPointsSubmit();"
                        OnClick="LinkButton_SubmitPoints_Click">
                        <i class="fa-solid fa-check"></i> Submit
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <script type="text/javascript">
            let spinWheelPointsModalInstance = null;

            function getSpinWheelPointsModal() {
                if (!spinWheelPointsModalInstance) {
                    spinWheelPointsModalInstance = new BNetModal('#spinWheelPointsModal');
                }
                return spinWheelPointsModalInstance;
            }

            function spinWheelPointsSanitizeInt(input) {
                if (!input || input.value === "") return;
                const cleaned = input.value.replace(/[^0-9]/g, "");
                if (input.value !== cleaned) {
                    input.value = cleaned;
                }
            }

            function spinWheelPointsUpdatePreview() {
                const txtPts = document.getElementById("<%= TextBox_Points.ClientID %>");
                const dispEl = document.getElementById("spinWheelPointsFormattedValue");
                const pts = txtPts ? (parseInt(txtPts.value, 10) || 0) : 0;
                if (dispEl) {
                    dispEl.textContent = pts + " pts";
                }
            }

            function resetSpinWheelPointsSubmitButton() {
                const btn = document.getElementById("<%= LinkButton_SubmitPoints.ClientID %>");
                if (btn) {
                    btn.classList.remove("disabled");
                    btn.style.pointerEvents = "";
                    btn.innerHTML = '<i class="fa-solid fa-check"></i> Submit';
                }
            }

            // options: { userId, memberName, role, points, description }
            function openSpinWheelPointsModal(options) {
                const opts = options || {};
                const hfUserId = document.getElementById("<%= HiddenField_PointsUserId.ClientID %>");
                const hfUserName = document.getElementById("<%= HiddenField_PointsUserName.ClientID %>");
                const hfRole = document.getElementById("<%= HiddenField_PointsUserRole.ClientID %>");
                const lblName = document.getElementById("<%= Label_PointsMemberName.ClientID %>");
                const lblRole = document.getElementById("<%= Label_PointsMemberRole.ClientID %>");
                const txtPts = document.getElementById("<%= TextBox_Points.ClientID %>");
                const txtDesc = document.getElementById("<%= TextBox_PointsDescription.ClientID %>");
                const errEl = document.getElementById("spinWheelPointsValidationMsg");

                const memberName = (opts.memberName || "").trim();
                const role = (opts.role || "MEMBER").trim();
                const pts = Number.isFinite(Number(opts.points)) ? Math.max(0, Math.floor(Number(opts.points))) : 0;

                if (hfUserId) hfUserId.value = opts.userId || "";
                if (hfUserName) hfUserName.value = memberName;
                if (hfRole) hfRole.value = role;
                if (lblName) lblName.textContent = memberName || "--";
                if (lblRole) lblRole.textContent = role;

                if (txtPts) txtPts.value = String(pts);
                if (txtDesc) txtDesc.value = (opts.description && opts.description.trim()) ? opts.description.trim() : "Spin Wheel Points";

                if (errEl) {
                    errEl.style.display = "none";
                    errEl.textContent = "";
                }

                resetSpinWheelPointsSubmitButton();
                spinWheelPointsUpdatePreview();

                spinWheelPointsModalInstance = new BNetModal('#spinWheelPointsModal');
                spinWheelPointsModalInstance.open();
            }

            function closeSpinWheelPointsModal() {
                window.__bnetPendingPointsModal = null;
                resetSpinWheelPointsSubmitButton();
                getSpinWheelPointsModal().close();
            }

            function validateAndDisableSpinWheelPointsSubmit() {
                const hfUserId = document.getElementById("<%= HiddenField_PointsUserId.ClientID %>");
                const hfUserName = document.getElementById("<%= HiddenField_PointsUserName.ClientID %>");
                const txtPts = document.getElementById("<%= TextBox_Points.ClientID %>");
                const errEl = document.getElementById("spinWheelPointsValidationMsg");

                const hasTarget = (hfUserId && hfUserId.value.trim() !== "") ||
                    (hfUserName && hfUserName.value.trim() !== "");
                const pts = txtPts ? parseInt(txtPts.value, 10) : 0;

                if (!hasTarget) {
                    if (errEl) {
                        errEl.textContent = "Please select a target member before submitting points.";
                        errEl.style.display = "block";
                    }
                    return false;
                }

                if (!Number.isFinite(pts) || pts <= 0) {
                    if (errEl) {
                        errEl.textContent = "Enter points greater than 0.";
                        errEl.style.display = "block";
                    }
                    return false;
                }

                if (errEl) {
                    errEl.style.display = "none";
                    errEl.textContent = "";
                }

                const btn = document.getElementById("<%= LinkButton_SubmitPoints.ClientID %>");
                if (btn) {
                    btn.classList.add("disabled");
                    btn.style.pointerEvents = "none";
                    btn.innerHTML = '<i class="fa fa-spinner fa-spin"></i> Saving...';
                }

                return true;
            }

            if (typeof Sys !== "undefined" && Sys.WebForms && Sys.WebForms.PageRequestManager) {
                Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                    spinWheelPointsModalInstance = new BNetModal("#spinWheelPointsModal");
                    resetSpinWheelPointsSubmitButton();

                    if (window.__bnetPendingPointsModal) {
                        const pending = window.__bnetPendingPointsModal;
                        window.__bnetPendingPointsModal = null;
                        openSpinWheelPointsModal(pending);
                    }
                });
            }
        </script>
    </ContentTemplate>
</asp:UpdatePanel>
