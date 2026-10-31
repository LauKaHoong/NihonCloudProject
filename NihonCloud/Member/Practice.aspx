<%@ Page Title="Practice" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Practice.aspx.cs" Inherits="NihonCloud.Member.Practice" %>

<asp:Content ID="PracticeContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="nc-page-head">
        <h1>Today</h1>
        <p>Hello, <asp:Literal ID="litName" runat="server" />. <asp:Literal ID="litLead" runat="server" /></p>
    </div>

    <%-- streak, today's progress, characters studied --%>
    <div class="row g-3 mb-4">
        <asp:Repeater ID="rptStats" runat="server">
            <ItemTemplate>
                <div class="col-12 col-sm-4">
                    <div class="nc-stat h-100">
                        <div class="nc-stat-value"><%#: Eval("Value") %></div>
                        <div class="nc-stat-label"><%#: Eval("Label") %></div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <%-- today's practice: says how many, not which ones --%>
    <section class="nc-panel mb-4" aria-labelledby="pcTitle">
        <div class="d-flex flex-wrap align-items-center justify-content-between gap-3">
            <div>
                <h2 id="pcTitle" class="h5 mb-1"><asp:Literal ID="litHubTitle" runat="server" /></h2>
                <p class="text-muted mb-0"><asp:Literal ID="litHubText" runat="server" /></p>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <label for="<%= ddlNewFrom.ClientID %>" class="small text-muted mb-0">New from</label>
                <asp:DropDownList ID="ddlNewFrom" runat="server" CssClass="form-select form-select-sm w-auto"
                    ToolTip="Which level new characters come from. Automatic goes in order: hiragana, katakana, then kanji."
                    AutoPostBack="true" OnSelectedIndexChanged="ddlNewFrom_SelectedIndexChanged" />
                <label for="<%= ddlGoal.ClientID %>" class="small text-muted mb-0 ms-2">Per day</label>
                <asp:DropDownList ID="ddlGoal" runat="server" CssClass="form-select form-select-sm w-auto"
                    AutoPostBack="true" OnSelectedIndexChanged="ddlGoal_SelectedIndexChanged">
                    <asp:ListItem Value="10">10 cards</asp:ListItem>
                    <asp:ListItem Value="15">15 cards</asp:ListItem>
                    <asp:ListItem Value="20">20 cards</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>
        <div class="mt-3">
            <%-- finished today: a badge and a quieter button; otherwise one main button --%>
            <asp:PlaceHolder ID="phDone" runat="server" Visible="false">
                <span class="badge nc-badge-good">All done for today</span>
                <a runat="server" href="~/Member/Daily" class="btn btn-outline-primary btn-sm ms-2">Practice again</a>
            </asp:PlaceHolder>
            <asp:HyperLink ID="lnkStart" runat="server" NavigateUrl="~/Member/Daily" CssClass="btn btn-primary" Visible="false" />
        </div>
        <p class="small text-muted mt-2 mb-0">New from: Automatic goes in order. Pick a level to learn its characters first. A change applies today if you haven't started, otherwise from tomorrow.</p>
    </section>

    <%-- characters answered wrong in a recent quiz; hidden when there are none --%>
    <asp:PlaceHolder ID="phWeak" runat="server" Visible="false">
        <section class="nc-panel nc-panel-tint mb-4" aria-labelledby="weakTitle">
            <h2 id="weakTitle" class="h6 mb-3">Worth another look</h2>
            <div class="d-flex flex-wrap gap-2">
                <asp:Repeater ID="rptWeak" runat="server">
                    <ItemTemplate>
                        <a class="btn btn-outline-primary" lang="ja" href='<%# ResolveUrl("~/Member/Writing?id=" + Eval("CharacterID")) %>'><%#: Eval("Symbol") %></a>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
            <p class="small text-muted mt-3 mb-0">You got these wrong in a recent quiz.</p>
        </section>
    </asp:PlaceHolder>

    <%-- six tiles: three to a row on a computer, two on a phone, so none is left on its own --%>
    <h2 class="h5 mb-3">Practice another way</h2>
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Quiz">
                <span class="nc-tile-glyph" lang="ja">問</span>
                <span class="nc-tile-title">Quiz</span>
                <span class="nc-tile-sub">Test what you know</span>
            </a>
        </div>
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Library">
                <span class="nc-tile-glyph" lang="ja">書</span>
                <span class="nc-tile-title">Library</span>
                <span class="nc-tile-sub">Find and write any character</span>
            </a>
        </div>
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Flashcards">
                <span class="nc-tile-glyph" lang="ja">札</span>
                <span class="nc-tile-title">Flashcards</span>
                <span class="nc-tile-sub">Review by memory</span>
            </a>
        </div>
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Decks">
                <span class="nc-tile-glyph" lang="ja">束</span>
                <span class="nc-tile-title">Decks</span>
                <span class="nc-tile-sub">Study your own sets of characters</span>
            </a>
        </div>
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Dashboard">
                <span class="nc-tile-glyph" lang="ja">進</span>
                <span class="nc-tile-title">Progress</span>
                <span class="nc-tile-sub">See how far you've come</span>
            </a>
        </div>
        <div class="col-6 col-md-4">
            <a class="nc-tile h-100" runat="server" href="~/Member/Forum">
                <span class="nc-tile-glyph" lang="ja">話</span>
                <span class="nc-tile-title">Forum</span>
                <span class="nc-tile-sub">Ask and help others</span>
            </a>
        </div>
    </div>

</asp:Content>



