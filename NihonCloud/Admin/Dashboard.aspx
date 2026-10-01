<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NihonCloud.Admin.Dashboard" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Admin dashboard</h2>
    <asp:GridView ID="gvStats" runat="server" CssClass="table table-bordered" />
</asp:Content>
