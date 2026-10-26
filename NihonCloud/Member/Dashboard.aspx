<%@ Page Title="Progress" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NihonCloud.Member.Dashboard" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head">
        <h1>Progress</h1>
        <p>Welcome back, <asp:Literal ID="litName" runat="server" />. Here is how far you have come.</p>
    </div>

    <%-- The level the member is working on now --%>
    <asp:Panel ID="pnlCurrent" runat="server" CssClass="nc-panel mb-4">
        <p class="text-uppercase small fw-bold text-primary mb-1">Current level</p>
        <h2 class="h4 mb-1"><asp:Literal ID="litCurrentLevel" runat="server" /></h2>
        <p class="text-muted mb-3"><asp:Literal ID="litCurrentSummary" runat="server" /></p>
        <div class="progress" style="height: 10px;">
            <asp:Panel ID="barMastered" runat="server" CssClass="progress-bar" />
        </div>
    </asp:Panel>

    <%-- Every level, with the member's progress or "Locked" --%>
    <section class="nc-panel mb-4" aria-labelledby="allLevels">
        <h2 id="allLevels" class="h5 mb-2">All levels</h2>
        <asp:Repeater ID="rptLevels" runat="server">
            <HeaderTemplate>
                <ul class="list-unstyled mb-0">
            </HeaderTemplate>
            <ItemTemplate>
                <li class='d-flex flex-wrap justify-content-between gap-2 py-2 border-top<%# (bool)Eval("IsUnlocked") ? "" : " text-muted" %>'>
                    <strong><%#: Eval("LevelName") %></strong>
                    <%# (bool)Eval("IsUnlocked")
                        ? "<span>" + Server.HtmlEncode((string)Eval("Summary")) + "</span>"
                        : "<span class=\"badge nc-badge-soft\">Locked</span>" %>
                </li>
            </ItemTemplate>
            <FooterTemplate>
                </ul>
            </FooterTemplate>
        </asp:Repeater>
    </section>
</asp:Content>
