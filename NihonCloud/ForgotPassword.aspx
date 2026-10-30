<%@ Page Title="Forgot password" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="NihonCloud.ForgotPassword" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-panel nc-auth">
        <div class="row g-0">
            <%-- Brand half: 忘 ("forget") draws itself with its stroke order --%>
            <div class="col-md-5 nc-auth-brand">
                <div id="authSheet" class="nc-sheet" data-char="忘" lang="ja" aria-hidden="true"></div>
                <div>
                    <h2 class="h4">It happens to everyone</h2>
                    <p class="text-muted mb-0">Set a new password and carry on learning.</p>
                    <ul>
                        <li>Your streak and progress are kept</li>
                        <li>Your decks stay as they are</li>
                        <li>Only your password changes</li>
                    </ul>
                </div>
            </div>

            <%-- Form half: step 1 checks who they are, step 2 sets the new password --%>
            <div class="col-md-7 nc-auth-form">
                <asp:Panel ID="pnlVerify" runat="server" DefaultButton="btnVerify">
                    <div class="nc-page-head">
                        <h1>Forgot password</h1>
                        <p>Enter your username and the email you registered with.</p>
                    </div>

                    <asp:ValidationSummary runat="server" ValidationGroup="verify" CssClass="alert alert-danger"
                        HeaderText="Please fix the following:" DisplayMode="BulletList" />

                    <asp:Label ID="lblError" runat="server" CssClass="alert alert-danger d-block" EnableViewState="false" Visible="false" />

                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label" Text="Username" />
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" autocomplete="username" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ValidationGroup="verify"
                            ErrorMessage="Username is required." CssClass="invalid-feedback" Display="Dynamic" />
                    </div>

                    <div class="mb-4">
                        <asp:Label runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" autocomplete="email" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ValidationGroup="verify"
                            ErrorMessage="Email is required." CssClass="invalid-feedback" Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnVerify" runat="server" Text="Continue" ValidationGroup="verify"
                        CssClass="btn btn-primary w-100" OnClick="btnVerify_Click" />
                </asp:Panel>

                <asp:Panel ID="pnlReset" runat="server" DefaultButton="btnReset" Visible="false">
                    <div class="nc-page-head">
                        <h1>Choose a new password</h1>
                        <p>For <strong><asp:Literal ID="litUsername" runat="server" Mode="Encode" /></strong>.</p>
                    </div>

                    <asp:ValidationSummary runat="server" ValidationGroup="reset" CssClass="alert alert-danger"
                        HeaderText="Please fix the following:" DisplayMode="BulletList" />

                    <div class="row g-3 mb-4">
                        <div class="col-sm-6">
                            <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="New password" />
                            <div class="input-group nc-password">
                                <asp:TextBox ID="txtPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="new-password" aria-describedby="passwordRules" />
                                <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                                    <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                                    <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                                </button>
                            </div>
                            <%-- Ticks as the member types (nihon-forms.js); the validators below still decide --%>
                            <ul id="passwordRules" class="nc-checklist" data-rules-for="<%= txtPassword.ClientID %>">
                                <li data-rule="length">8+ characters</li>
                                <li data-rule="letter">A letter</li>
                                <li data-rule="digit">A digit</li>
                            </ul>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ValidationGroup="reset"
                                ErrorMessage="Password is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword" ValidationGroup="reset"
                                ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                                ErrorMessage="Password must be at least 8 characters and include a letter and a digit."
                                CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-sm-6">
                            <asp:Label runat="server" AssociatedControlID="txtConfirmPassword" CssClass="form-label" Text="Confirm password" />
                            <div class="input-group nc-password">
                                <asp:TextBox ID="txtConfirmPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="new-password" aria-describedby="confirmRules" />
                                <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                                    <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                                    <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                                </button>
                            </div>
                            <ul id="confirmRules" class="nc-checklist" data-rules-for="<%= txtConfirmPassword.ClientID %>" data-match-with="<%= txtPassword.ClientID %>">
                                <li data-rule="match">Passwords match</li>
                            </ul>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirmPassword" ValidationGroup="reset"
                                ErrorMessage="Please confirm your password." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:CompareValidator runat="server" ControlToValidate="txtConfirmPassword" ValidationGroup="reset"
                                ControlToCompare="txtPassword" ErrorMessage="Passwords do not match."
                                CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>

                    <asp:Button ID="btnReset" runat="server" Text="Save new password" ValidationGroup="reset"
                        CssClass="btn btn-primary w-100" OnClick="btnReset_Click" />
                </asp:Panel>

                <p class="mt-3 mb-0 text-center">Remembered it? <a runat="server" href="~/Login">Back to log in</a></p>
            </div>
        </div>
    </div>

    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
