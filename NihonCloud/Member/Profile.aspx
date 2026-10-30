<%@ Page Title="Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="NihonCloud.Member.Profile" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head">
        <h1>Your profile</h1>
        <p>Update your details or change your password.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

    <div class="row g-4">
        <div class="col-lg-8">
            <%-- name, username, email --%>
            <asp:Panel ID="pnlDetails" runat="server" CssClass="nc-panel mb-4" DefaultButton="btnSaveDetails">
                <h2 class="h5 mb-3">Your details</h2>
                <asp:ValidationSummary runat="server" ValidationGroup="details" CssClass="alert alert-danger"
                    HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtFullName" CssClass="form-label" Text="Full name" />
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ValidationGroup="details"
                        ErrorMessage="Full name is required." CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label" Text="Username" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="20" />
                    <div class="form-text">3-20 letters, digits or underscores. Other members see this on your forum posts.</div>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ValidationGroup="details"
                        ErrorMessage="Username is required." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername" ValidationGroup="details"
                        ValidationExpression="^[A-Za-z0-9_]{3,20}$"
                        ErrorMessage="Username must be 3-20 letters, digits or underscores."
                        CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:CustomValidator ID="cvUsernameTaken" runat="server" ControlToValidate="txtUsername" ValidationGroup="details"
                        ErrorMessage="That username is already taken." CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ValidationGroup="details"
                        ErrorMessage="Email is required." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationGroup="details"
                        ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                        ErrorMessage="Enter a valid email address." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:CustomValidator ID="cvEmailTaken" runat="server" ControlToValidate="txtEmail" ValidationGroup="details"
                        ErrorMessage="Another account already uses that email." CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <asp:Button ID="btnSaveDetails" runat="server" Text="Save details" CssClass="btn btn-primary"
                    ValidationGroup="details" OnClick="btnSaveDetails_Click" />
            </asp:Panel>

            <%-- password: the current one is needed to set a new one --%>
            <asp:Panel ID="pnlPassword" runat="server" CssClass="nc-panel mb-4" DefaultButton="btnChangePassword">
                <h2 class="h5 mb-3">Change password</h2>
                <asp:ValidationSummary runat="server" ValidationGroup="password" CssClass="alert alert-danger"
                    HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtCurrentPassword" CssClass="form-label" Text="Current password" />
                    <div class="input-group nc-password">
                        <asp:TextBox ID="txtCurrentPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="current-password" />
                        <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                            <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                            <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                        </button>
                    </div>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCurrentPassword" ValidationGroup="password"
                        ErrorMessage="Enter your current password." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:CustomValidator ID="cvCurrentPassword" runat="server" ControlToValidate="txtCurrentPassword" ValidationGroup="password"
                        ErrorMessage="Your current password is not correct." CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtNewPassword" CssClass="form-label" Text="New password" />
                    <div class="input-group nc-password">
                        <asp:TextBox ID="txtNewPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="new-password" />
                        <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                            <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                            <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                        </button>
                    </div>
                    <div class="form-text">At least 8 characters, with a letter and a digit</div>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNewPassword" ValidationGroup="password"
                        ErrorMessage="Enter a new password." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtNewPassword" ValidationGroup="password"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                        ErrorMessage="New password must be at least 8 characters and include a letter and a digit."
                        CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtConfirmPassword" CssClass="form-label" Text="Confirm new password" />
                    <div class="input-group nc-password">
                        <asp:TextBox ID="txtConfirmPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="new-password" />
                        <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                            <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                            <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                        </button>
                    </div>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirmPassword" ValidationGroup="password"
                        ErrorMessage="Confirm your new password." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword"
                        ValidationGroup="password" ErrorMessage="The new passwords do not match."
                        CssClass="invalid-feedback" Display="Dynamic" />
                </div>
                <asp:Button ID="btnChangePassword" runat="server" Text="Change password" CssClass="btn btn-primary"
                    ValidationGroup="password" OnClick="btnChangePassword_Click" />
            </asp:Panel>
        </div>

        <%-- read-only account facts --%>
        <div class="col-lg-4">
            <aside class="nc-panel nc-panel-tint">
                <h2 class="h6 mb-3">Your account</h2>
                <dl class="mb-0">
                    <dt class="small text-muted fw-normal">Member since</dt>
                    <dd class="fw-semibold"><asp:Literal ID="litJoined" runat="server" /></dd>
                    <dt class="small text-muted fw-normal">Account type</dt>
                    <dd class="fw-semibold mb-0"><asp:Literal ID="litRole" runat="server" /></dd>
                </dl>
            </aside>
        </div>
    </div>

    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
