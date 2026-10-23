<%@ Page Title="Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="NihonCloud.WebForm2" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row">
        <div class="col-md-6">
            <h2>Create your account</h2>

            <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnRegister">
                <asp:ValidationSummary ID="vsRegister" runat="server" CssClass="alert alert-danger"
                    HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtFullName" Text="Full name" />
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName"
                        ErrorMessage="Full name is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtUsername" Text="Username" />
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="20" />
                    <small class="text-muted">3-20 letters, digits or underscores</small>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername"
                        ErrorMessage="Username is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtUsername"
                        ValidationExpression="^[A-Za-z0-9_]{3,20}$"
                        ErrorMessage="Username must be 3-20 letters, digits or underscores." Text="*"
                        CssClass="text-danger" Display="Dynamic" />
                    <asp:CustomValidator ID="cvUsernameTaken" runat="server"
                        ErrorMessage="That username is already taken." Display="None" />
                </div>

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="100" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail"
                        ErrorMessage="Email is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                        ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$"
                        ErrorMessage="Enter a valid email address." Text="*" CssClass="text-danger" Display="Dynamic" />
                    <asp:CustomValidator ID="cvEmailTaken" runat="server"
                        ErrorMessage="An account with that email already exists." Display="None" />
                </div>

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Password" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <small class="text-muted">At least 8 characters, with a letter and a digit</small>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword"
                        ErrorMessage="Password is required." Text="*" CssClass="text-danger" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPassword"
                        ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$"
                        ErrorMessage="Password must be at least 8 characters and include a letter and a digit."
                        Text="*" CssClass="text-danger" Display="Dynamic" />
                </div>

                <div class="form-group mb-3">
                    <asp:Label runat="server" AssociatedControlID="txtConfirmPassword" Text="Confirm password" />
                    <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Please confirm your password." Text="*" CssClass="text-danger" Display="Dynamic" />
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtPassword" ErrorMessage="Passwords do not match." Text="*"
                        CssClass="text-danger" Display="Dynamic" />
                </div>

                <asp:Button ID="btnRegister" runat="server" Text="Create account"
                    CssClass="btn btn-primary" OnClick="btnRegister_Click" />
            </asp:Panel>

            <asp:Panel ID="pnlDone" runat="server" Visible="false" CssClass="alert alert-success">
                Account created. <a runat="server" href="~/Login">Log in now</a>.
            </asp:Panel>
        </div>
    </div>
</asp:Content>
