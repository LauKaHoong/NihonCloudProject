<%@ Page Title="Progress" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NihonCloud.Member.Dashboard" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Welcome back, <asp:Literal ID="litName" runat="server" /></h2>

    <%-- The level the member is working on now --%>
    <asp:Panel ID="pnlCurrent" runat="server" CssClass="card border-primary my-4">
        <div class="card-body">
            <p class="text-uppercase small fw-bold text-primary mb-1">Current level</p>
            <h3 class="card-title"><asp:Literal ID="litCurrentLevel" runat="server" /></h3>
            <p class="mb-2"><asp:Literal ID="litCurrentSummary" runat="server" /></p>
            <div class="progress" style="height: 10px;">
                <asp:Panel ID="barMastered" runat="server" CssClass="progress-bar" />
            </div>
        </div>
    </asp:Panel>

    <%-- Every level, with the member's progress or "Locked" --%>
    <h3>All levels</h3>
    <asp:Repeater ID="rptLevels" runat="server">
        <HeaderTemplate>
            <ul class="list-group">
        </HeaderTemplate>
        <ItemTemplate>
            <li class='list-group-item d-flex justify-content-between<%# (bool)Eval("IsUnlocked") ? "" : " text-muted" %>'>
                <strong><%#: Eval("LevelName") %></strong>
                <span><%#: Eval("Summary") %></span>
            </li>
        </ItemTemplate>
        <FooterTemplate>
            </ul>
        </FooterTemplate>
    </asp:Repeater>
</asp:Content>
