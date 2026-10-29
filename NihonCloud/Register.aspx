<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="NihonCloud.Register" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-panel nc-auth">
        <div class="row g-0">
            <%-- Brand half: あ draws itself with its stroke order --%>
            <div class="col-md-5 nc-auth-brand">
                <div id="authSheet" class="nc-sheet" data-char="あ" lang="ja" aria-hidden="true"></div>
                <div>
                    <h2 class="h4">Start writing Japanese</h2>
                    <p class="text-muted mb-0">Free, and you can start learning hiragana straight away.</p>
                    <ul>
                        <li>Learn hiragana, katakana and kanji</li>
                        <li>Hear every character</li>
                        <li>Track your level as you go</li>
                    </ul>
                </div>
            </div>

            <%-- Form half --%>
            <div class="col-md-7 nc-auth-form">
                <div class="nc-page-head">
                    <h1>Create your account</h1>
                    <p>It takes less than a minute.</p>
                </div>

                <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnRegister">
                    <asp:ValidationSummary ID="vsRegister" runat="server" CssClass="alert alert-danger"
                        HeaderText="Please fix the following:" DisplayMode="BulletList" />

                    <div class="row g-3 mb-3">
                        <div class="col-sm-6">
                            <asp:Label runat="server" AssociatedControlID="txtFullName" CssClass="form-label" Text="Full name" />
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" autocomplete="name" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName"
                                ErrorMessage="Full name is required." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-sm-6">
                            <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label" Text="Username" />
                            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="20" autocomplete="username" aria-describedby="usernameHelp" />
                            <div id="usernameHelp" class="form-text">3-20 letters, digits or _</div>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                                ErrorMessage="Username is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername"
                                ValidationExpression="^[A-Za-z0-9_]{3,20}$"
                                ErrorMessage="Username must be 3-20 letters, digits or underscores."
                                CssClass="invalid-feedback" Display="Dynamic" />
                            <%-- Checked on the server only (the database knows which names exist) --%>
                            <asp:CustomValidator ID="cvUsernameTaken" runat="server" ControlToValidate="txtUsername"
                                ErrorMessage="That username is already taken." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="100" autocomplete="email" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                            ErrorMessage="Email is required." CssClass="invalid-feedback" Display="Dynamic" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                            ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                            ErrorMessage="Enter a valid email address." CssClass="invalid-feedback" Display="Dynamic" />
                        <asp:CustomValidator ID="cvEmailTaken" runat="server" ControlToValidate="txtEmail"
                            ErrorMessage="An account with that email already exists." CssClass="invalid-feedback" Display="Dynamic" />
                    </div>

                    <div class="row g-3 mb-4">
                        <div class="col-sm-6">
                            <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="Password" />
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
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                                ErrorMessage="Password is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword"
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
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirmPassword"
                                ErrorMessage="Please confirm your password." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:CompareValidator runat="server" ControlToValidate="txtConfirmPassword"
                                ControlToCompare="txtPassword" ErrorMessage="Passwords do not match."
                                CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>

                    <asp:Button ID="btnRegister" runat="server" Text="Create account"
                        CssClass="btn btn-primary w-100" OnClick="btnRegister_Click" />
                </asp:Panel>

                <p class="mt-3 mb-0 text-center">Already have an account? <a runat="server" href="~/Login">Log in</a></p>
            </div>
        </div>
    </div>

    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
