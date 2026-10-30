<%@ Page Title="Log in" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="NihonCloud.Login" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-panel nc-auth">
        <div class="row g-0">
            <%-- Brand half: 日 draws itself with its stroke order --%>
            <div class="col-md-5 nc-auth-brand">
                <div id="authSheet" class="nc-sheet" data-char="日" lang="ja" aria-hidden="true"></div>
                <div>
                    <h2 class="h4">Welcome back</h2>
                    <p class="text-muted mb-0">Log in and your daily streak keeps going.</p>
                    <ul>
                        <li>Today's practice is ready for you</li>
                        <li>Your levels and progress are saved</li>
                        <li>Pick up where you left off</li>
                    </ul>
                </div>
            </div>

            <%-- Form half --%>
            <div class="col-md-7 nc-auth-form">
                <div class="nc-page-head">
                    <h1>Log in</h1>
                    <p>Welcome back. Pick up where you left off.</p>
                </div>

                <asp:Label ID="lblNotice" runat="server" CssClass="alert alert-info d-block" EnableViewState="false" Visible="false" />

                <asp:Panel runat="server" DefaultButton="btnLogin">
                    <asp:ValidationSummary runat="server" CssClass="alert alert-danger"
                        HeaderText="Please fix the following:" DisplayMode="BulletList" />

                    <asp:Label ID="lblError" runat="server" CssClass="alert alert-danger d-block" EnableViewState="false" Visible="false" />

                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label" Text="Username" />
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" autocomplete="username" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                            ErrorMessage="Username is required." CssClass="invalid-feedback" Display="Dynamic" />
                    </div>

                    <div class="mb-4">
                        <div class="d-flex justify-content-between">
                            <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="Password" />
                            <a runat="server" href="~/ForgotPassword" class="small">Forgot password?</a>
                        </div>
                        <div class="input-group nc-password">
                            <asp:TextBox ID="txtPassword" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="Password" autocomplete="current-password" />
                            <button type="button" class="btn" data-toggle-password aria-label="Show password" aria-pressed="false">
                                <svg class="nc-eye-on" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/></svg>
                                <svg class="nc-eye-off d-none" viewBox="0 0 24 24" width="20" height="20" aria-hidden="true" focusable="false"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/><circle cx="12" cy="12" r="3" fill="none" stroke="currentColor" stroke-width="2"/><path d="M4 4l16 16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                            </button>
                        </div>
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                            ErrorMessage="Password is required." CssClass="invalid-feedback" Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn btn-primary w-100" OnClick="btnLogin_Click" />
                </asp:Panel>

                <p class="mt-3 mb-0 text-center">No account yet? <a runat="server" href="~/Register">Register for free</a></p>
            </div>
        </div>
    </div>

    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
