<%@ Page Title="Something went wrong" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="NihonCloud.Error" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head">
        <h1><asp:Literal ID="litHeading" runat="server" /></h1>
        <p><asp:Literal ID="litText" runat="server" /></p>
    </div>

    <asp:HyperLink ID="lnkHome" runat="server" CssClass="btn btn-primary" Text="Back to home" />
</asp:Content>
