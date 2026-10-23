<%@ Page Title="Log in" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="NihonCloud.Login" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row">
        <div class="col-md-5">
            <h2>Log in</h2>

            <asp:Label ID="lblNotice" runat="server" CssClass="alert alert-info d-block" Visible="false" />

            <asp:Panel runat="server" DefaultButton="btnLogin">
                <asp:ValidationSummary runat="server" CssClass="alert alert-danger" />

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                        ErrorMessage="Username is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Password" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ErrorMessage="Password is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <asp:Label ID="lblError" runat="server" CssClass="text-danger d-block mb-3" EnableViewState="false" />
                <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn btn-primary" OnClick="btnLogin_Click" />
            </asp:Panel>

            <p class="mt-3">No account yet? <a runat="server" href="~/Register">Register</a></p>
        </div>
    </div>
</asp:Content>
