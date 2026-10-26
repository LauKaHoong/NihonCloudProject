<%@ Page Title="Log in" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="NihonCloud.Login" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-5">
            <div class="nc-page-head">
                <h1>Log in</h1>
                <p>Welcome back. Pick up where you left off.</p>
            </div>

            <asp:Label ID="lblNotice" runat="server" CssClass="alert alert-info d-block" Visible="false" />

            <asp:Panel runat="server" DefaultButton="btnLogin" CssClass="nc-panel">
                <asp:ValidationSummary runat="server" CssClass="alert alert-danger" />

                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label" Text="Username" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" autocomplete="username" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                        ErrorMessage="Username is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="Password" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" autocomplete="current-password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ErrorMessage="Password is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <asp:Label ID="lblError" runat="server" CssClass="text-danger d-block mb-3" EnableViewState="false" />
                <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn btn-primary w-100" OnClick="btnLogin_Click" />
            </asp:Panel>

            <p class="mt-3 text-center">No account yet? <a runat="server" href="~/Register">Register for free</a></p>
        </div>
    </div>
</asp:Content>
